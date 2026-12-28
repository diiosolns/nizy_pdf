import Flutter
import UIKit

/// The screen and the share sheet. The Dart side is `device.dart`.
final class DeviceControls {
  static let shared = DeviceControls()

  private var channel: FlutterMethodChannel?

  func attach(to messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "nizy_pdf/device", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let arguments = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "keepScreenOn":
        // iOS ignores this by itself while the app is in the background.
        UIApplication.shared.isIdleTimerDisabled = arguments["on"] as? Bool ?? false
        result(nil)
      case "shareText":
        Self.share(arguments["text"] as? String ?? "")
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel
  }

  private static func share(_ text: String) {
    guard let screen = DocumentAccess.topScreen() else { return }
    let sheet = UIActivityViewController(activityItems: [text], applicationActivities: nil)
    // An iPad needs a place to point the sheet at.
    sheet.popoverPresentationController?.sourceView = screen.view
    sheet.popoverPresentationController?.sourceRect = CGRect(
      x: screen.view.bounds.midX, y: screen.view.bounds.midY, width: 0, height: 0)
    sheet.popoverPresentationController?.permittedArrowDirections = []
    screen.present(sheet, animated: true)
  }
}
