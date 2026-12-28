import Flutter
import UIKit
import UniformTypeIdentifiers

/// Files outside the app. The Dart side is `document_access.dart`.
///
/// State is only touched on the main thread. File work runs in the background.
final class DocumentAccess: NSObject, UIDocumentPickerDelegate {
  static let shared = DocumentAccess()

  private struct Failure: Error {
    let code: String
  }

  private var channel: FlutterMethodChannel?
  private var pickResult: FlutterResult?
  private var pickMany = false
  private var saveResult: FlutterResult?

  /// Holds the file with its proper name while the save screen is open.
  private var saveFolder: URL?
  private var incoming: URL?

  /// Permission belongs to the URL object the system handed over, so those
  /// objects are kept while the app runs.
  private var handedOver: [String: URL] = [:]

  /// Files being read, by token.
  private var reading: [Int: URL] = [:]
  private var nextToken = 0

  private let files = DispatchQueue(
    label: "nizy_pdf.documents", qos: .userInitiated, attributes: .concurrent)

  func attach(to messenger: FlutterBinaryMessenger) {
    keepLibraryOutOfBackups()
    let channel = FlutterMethodChannel(name: "nizy_pdf/documents", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
    self.channel = channel
  }

  /// Takes a file that another app sent.
  func receive(_ url: URL?) {
    guard let url, url.isFileURL else { return }
    handedOver[url.absoluteString] = url
    incoming = url
    channel?.invokeMethod("incoming", arguments: nil)
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "pick":
      pick(many: false, result)
    case "pickMany":
      pick(many: true, result)
    case "save":
      save(
        path: arguments["path"] as? String ?? "",
        name: arguments["name"] as? String ?? "document.pdf", result)
    case "freeSpace":
      let folder = URL(fileURLWithPath: arguments["path"] as? String ?? "")
      work(result) {
        try folder.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
          .volumeAvailableCapacityForImportantUsage
      }
    case "takeIncoming":
      result(incoming?.absoluteString)
      incoming = nil
    case "describe":
      let source = handle(for: arguments)
      work(result) { try Self.describe(source()) }
    case "open":
      let source = handle(for: arguments)
      files.async {
        do {
          let url = try source()
          let scoped = url.startAccessingSecurityScopedResource()
          do {
            // Waits for iCloud to download the file.
            try Self.coordinate(url) { _ in }
          } catch {
            if scoped { url.stopAccessingSecurityScopedResource() }
            throw error
          }
          DispatchQueue.main.async {
            self.nextToken += 1
            if scoped { self.reading[self.nextToken] = url }
            result(["path": url.path, "token": self.nextToken])
          }
        } catch {
          Self.fail(result, error)
        }
      }
    case "close":
      if let token = arguments["token"] as? Int {
        reading.removeValue(forKey: token)?.stopAccessingSecurityScopedResource()
      }
      result(nil)
    case "copy":
      let source = handle(for: arguments)
      let target = URL(fileURLWithPath: arguments["path"] as? String ?? "")
      work(result) {
        try Self.copy(source(), to: target)
        return nil
      }
    case "exists":
      let sources = (arguments["files"] as? [[String: Any]] ?? []).map(handle(for:))
      work(result) { sources.map { (Self.exists($0) as Any?) ?? NSNull() } }
    case "share":
      let source = handle(for: arguments)
      share(
        path: arguments["path"] as? String, source: source,
        name: arguments["name"] as? String ?? "document.pdf", result)
    case "print":
      let source = handle(for: arguments)
      printFile(
        path: arguments["path"] as? String, source: source,
        name: arguments["name"] as? String ?? "document.pdf", result)
    case "release":
      if let uri = arguments["uri"] as? String { handedOver[uri] = nil }
      result(nil)
    default:
      // Renaming a single picked file is not allowed on iOS.
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: Finding and describing files

  /// Finds the file again: from this run, from its bookmark, or by address.
  private func handle(for arguments: [String: Any]) -> () throws -> URL {
    let uri = arguments["uri"] as? String ?? ""
    let known = handedOver[uri]
    let bookmark = (arguments["bookmark"] as? FlutterStandardTypedData)?.data
    return {
      if let known { return known }
      if let bookmark {
        var stale = false
        guard let url = try? URL(resolvingBookmarkData: bookmark, bookmarkDataIsStale: &stale)
        else { throw Failure(code: "not_found") }
        return url
      }
      guard let url = URL(string: uri), url.isFileURL else { throw Failure(code: "not_found") }
      return url
    }
  }

  private static func describe(_ url: URL) throws -> [String: Any?] {
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    let values = try? url.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
    // Files in the inbox are ours to move, so they get a private copy instead.
    let bookmark = isInInbox(url) ? nil : try? url.bookmarkData()
    return [
      "uri": url.absoluteString,
      "bookmark": bookmark.map { FlutterStandardTypedData(bytes: $0) },
      "name": url.lastPathComponent,
      "size": values?.fileSize,
      "modified": values?.contentModificationDate.map { Int($0.timeIntervalSince1970 * 1000) },
      "persistent": bookmark != nil,
      "canRename": false,
    ]
  }

  /// Nil when it cannot be told, as with an iCloud file that is not downloaded.
  private static func exists(_ source: () throws -> URL) -> Bool? {
    guard let url = try? source() else { return false }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    if (try? url.checkResourceIsReachable()) == true { return true }
    return FileManager.default.isUbiquitousItem(at: url) ? nil : false
  }

  private static func isInInbox(_ url: URL) -> Bool {
    guard
      let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    else { return false }
    let inbox = documents.appendingPathComponent("Inbox").resolvingSymlinksInPath().path + "/"
    return url.resolvingSymlinksInPath().path.hasPrefix(inbox)
  }

  private static func copy(_ url: URL, to target: URL) throws {
    if isInInbox(url) {
      try FileManager.default.moveItem(at: url, to: target)
      return
    }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    try coordinate(url) { try FileManager.default.copyItem(at: $0, to: target) }
  }

  private static func coordinate(_ url: URL, _ read: (URL) throws -> Void) throws {
    var coordinationError: NSError?
    var readError: Error?
    NSFileCoordinator().coordinate(
      readingItemAt: url, options: .withoutChanges, error: &coordinationError
    ) { actual in
      do { try read(actual) } catch { readError = error }
    }
    if let error = coordinationError ?? readError { throw error }
  }

  // MARK: Picking and sharing

  private func pick(many: Bool, _ result: @escaping FlutterResult) {
    guard pickResult == nil, let screen = Self.topScreen() else {
      result(nil)
      return
    }
    pickResult = result
    pickMany = many
    let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.pdf])
    picker.allowsMultipleSelection = many
    picker.delegate = self
    screen.present(picker, animated: true)
  }

  func documentPicker(
    _ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]
  ) {
    if finishSaving(true) { return }
    for url in urls { handedOver[url.absoluteString] = url }
    if pickMany {
      pickResult?(urls.map(\.absoluteString))
    } else {
      pickResult?(urls.first?.absoluteString)
    }
    pickResult = nil
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    if finishSaving(false) { return }
    pickResult?(nil)
    pickResult = nil
  }

  /// Asks for a place outside the app and lets iOS copy the file there.
  private func save(path: String, name: String, _ result: @escaping FlutterResult) {
    guard pickResult == nil, saveResult == nil, let screen = Self.topScreen() else {
      result(false)
      return
    }
    do {
      let (url, folder) = try Self.named(name, path: path)
      saveResult = result
      saveFolder = folder
      let picker = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
      picker.delegate = self
      screen.present(picker, animated: true)
    } catch {
      Self.fail(result, error)
    }
  }

  /// Returns false when the picker was open for something else.
  private func finishSaving(_ saved: Bool) -> Bool {
    guard let result = saveResult else { return false }
    saveResult = nil
    if let folder = saveFolder { try? FileManager.default.removeItem(at: folder) }
    saveFolder = nil
    result(saved)
    return true
  }

  /// A link to a file of the app with the right name, so that others do not
  /// see our file name. The caller deletes the folder.
  private static func named(_ name: String, path: String) throws -> (url: URL, folder: URL) {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let url = folder.appendingPathComponent(name.replacingOccurrences(of: "/", with: "-"))
    try FileManager.default.linkItem(at: URL(fileURLWithPath: path), to: url)
    return (url, folder)
  }

  private func share(
    path: String?, source: () throws -> URL, name: String, _ result: @escaping FlutterResult
  ) {
    do {
      guard let screen = Self.topScreen() else { throw Failure(code: "unknown") }
      let url: URL
      var folder: URL?
      if let path {
        let link = try Self.named(name, path: path)
        url = link.url
        folder = link.folder
      } else {
        url = try source()
      }
      let scoped = url.startAccessingSecurityScopedResource()
      let sheet = UIActivityViewController(activityItems: [url], applicationActivities: nil)
      sheet.completionWithItemsHandler = { _, _, _, _ in
        if scoped { url.stopAccessingSecurityScopedResource() }
        if let folder { try? FileManager.default.removeItem(at: folder) }
      }
      // An iPad needs a place to point the sheet at.
      sheet.popoverPresentationController?.sourceView = screen.view
      sheet.popoverPresentationController?.sourceRect = CGRect(
        x: screen.view.bounds.midX, y: screen.view.bounds.midY, width: 0, height: 0)
      sheet.popoverPresentationController?.permittedArrowDirections = []
      screen.present(sheet, animated: true)
      result(nil)
    } catch {
      Self.fail(result, error)
    }
  }

  /// Answers when iOS no longer needs the file, also when nothing was printed.
  private func printFile(
    path: String?, source: () throws -> URL, name: String, _ result: @escaping FlutterResult
  ) {
    do {
      let url = try path.map { URL(fileURLWithPath: $0) } ?? source()
      let scoped = url.startAccessingSecurityScopedResource()
      func release() {
        if scoped { url.stopAccessingSecurityScopedResource() }
      }
      guard UIPrintInteractionController.isPrintingAvailable,
        UIPrintInteractionController.canPrint(url), let view = Self.topScreen()?.view
      else {
        release()
        throw Failure(code: "cannot_print")
      }
      let info = UIPrintInfo.printInfo()
      info.outputType = .general
      info.jobName = name
      let printer = UIPrintInteractionController.shared
      printer.printInfo = info
      printer.printingItem = url
      let finished: UIPrintInteractionController.CompletionHandler = { printer, _, error in
        printer.printingItem = nil
        release()
        if error == nil {
          result(nil)
        } else {
          Self.fail(result, Failure(code: "cannot_print"))
        }
      }
      // An iPad needs a place to point the sheet at.
      let shown =
        UIDevice.current.userInterfaceIdiom == .pad
        ? printer.present(
          from: CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0),
          in: view, animated: true, completionHandler: finished)
        : printer.present(animated: true, completionHandler: finished)
      if !shown {
        release()
        throw Failure(code: "cannot_print")
      }
    } catch {
      Self.fail(result, error)
    }
  }

  static func topScreen() -> UIViewController? {
    let scene = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }.first
    var screen = scene?.windows.first { $0.isKeyWindow }?.rootViewController
    while let next = screen?.presentedViewController { screen = next }
    return screen
  }

  // MARK: Helpers

  private func work(_ result: @escaping FlutterResult, _ action: @escaping () throws -> Any?) {
    files.async {
      do {
        let value = try action()
        DispatchQueue.main.async { result(value) }
      } catch {
        Self.fail(result, error)
      }
    }
  }

  /// Sends only a code, because the error text can hold a file name.
  private static func fail(_ result: @escaping FlutterResult, _ error: Error) {
    let code: String
    switch error {
    case let failure as Failure: code = failure.code
    case CocoaError.fileNoSuchFile, CocoaError.fileReadNoSuchFile: code = "not_found"
    case CocoaError.fileReadNoPermission: code = "access_lost"
    case CocoaError.fileWriteOutOfSpace: code = "low_storage"
    default: code = "unknown"
    }
    DispatchQueue.main.async { result(FlutterError(code: code, message: nil, details: nil)) }
  }

  private func keepLibraryOutOfBackups() {
    guard
      let support = FileManager.default.urls(
        for: .applicationSupportDirectory, in: .userDomainMask
      ).first
    else { return }
    var library = support.appendingPathComponent("library", isDirectory: true)
    try? FileManager.default.createDirectory(at: library, withIntermediateDirectories: true)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try? library.setResourceValues(values)
  }
}
