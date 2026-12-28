import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../documents/document_failure.dart';
import '../documents/document_source.dart';

/// Returns null when the user gives up. Called again after a wrong password.
typedef AskPassword = Future<String?> Function();

/// The user closed the password prompt.
class PasswordCancelled implements Exception {
  const PasswordCancelled();
}

/// An open PDF together with the file it reads from.
class OpenPdf {
  OpenPdf._(this.pdf, this._source, this.label, {required this.locked});

  final PdfDocument pdf;
  final DocumentSource _source;

  /// Names the document inside pdfrx, which writes it to the log. The path is
  /// not used, because it can hold the file name.
  final String label;

  /// It needed a password.
  final bool locked;

  int get pageCount => pdf.pages.length;
  int get sizeBytes => _source.size;

  /// What the author allows. An unprotected document allows everything.
  bool get allowsCopying => pdf.permissions?.allowsCopying ?? true;
  bool get allowsPrinting => pdf.permissions?.allowsPrinting ?? true;

  /// Whether the tools may use it. A new file has no protection, so making one
  /// would lift every limit the author has set, not only the one on pages.
  bool get allowsNewFiles {
    final permissions = pdf.permissions;
    return permissions == null ||
        permissions.allowsDocumentAssembly &&
            permissions.allowsCopying &&
            permissions.allowsPrinting;
  }

  /// The pages as the file has them, while the view is turned.
  List<PdfPage>? _unturned;

  late final Future<List<PdfOutlineNode>> outline = pdf.loadOutline();

  /// Shows every page turned by [turns] quarters to the right. The file does
  /// not change.
  Future<void> turn(int turns) async {
    if (turns == 0 && _unturned == null) return;
    // The turn adds to each page's own rotation, which is known once loaded.
    await pdf.loadPagesProgressively<void>();
    final pages = _unturned ??= pdf.pages;
    pdf.pages = [
      for (final page in pages) page.rotatedBy(PdfPageRotation.values[turns]),
    ];
    if (turns == 0) _unturned = null;
  }

  /// Whether any page has text. A scan has only pictures. With [near], only a
  /// few pages from that one on are looked at.
  Future<bool> hasText({int? near}) async {
    final first = near ?? 1;
    final last = near == null ? pageCount : min(near + 3, pageCount);
    final numbers = [for (var n = first; n <= last; n++) n];
    await pdf.loadPageMetadata(pageNumbers: numbers);
    final texts = PdfPageSearchTextCache.forDocument(pdf);
    for (final number in numbers) {
      final text = await texts.load(pdf.pages[number - 1]);
      if (text != null && text.trim().isNotEmpty) return true;
    }
    return false;
  }

  /// Writes a copy that needs no password.
  Future<void> writeUnlocked(
    String path, {
    PdfDocumentSaveCancellationToken? cancellation,
  }) async {
    // Saving would make a turned view part of the file.
    final turned = pdf.pages;
    if (_unturned case final pages?) pdf.pages = pages;
    final file = await File(path).open(mode: FileMode.writeOnly);
    try {
      await pdf.saveTo(
        (chunk, _) async {
          await file.writeFrom(chunk);
          return chunk.length;
        },
        removeSecurity: true,
        cancellationToken: cancellation,
      );
    } finally {
      await file.close();
      if (_unturned != null) pdf.pages = turned;
    }
  }

  Future<void> close() async {
    await pdf.dispose();
    _source.close();
  }
}

/// PDFium, through pdfrx.
class PdfEngine {
  static const _unsupportedSecurity = 5;

  /// Bytes. Files of other apps up to this size are read into memory. Without
  /// that, PDFium asks the UI thread for every small part, which are thousands
  /// in a long document.
  static const _keptInMemory = 16 * 1024 * 1024;
  static var _opened = 0;

  /// Deletes unlocked copies that pdfrx was still writing when the app was
  /// closed.
  static Future<void> cleanUp() async {
    final started = DateTime.now();
    try {
      await for (final entry in Directory.systemTemp.list()) {
        if (entry is Directory &&
            p.basename(entry.path).startsWith('pdfrx-save-') &&
            (await entry.stat()).modified.isBefore(started)) {
          await entry.delete(recursive: true);
        }
      }
    } on FileSystemException {
      // The system clears this folder too.
    }
  }

  /// Takes over [source] and closes it, also when opening fails.
  Future<OpenPdf> open(
    DocumentSource source, {
    required AskPassword askPassword,
  }) async {
    final label = 'document-${_opened++}';
    var locked = false;
    Future<String?> password() {
      locked = true;
      return askPassword();
    }

    try {
      if (source.size == 0) {
        throw const DocumentFailure(DocumentProblem.corrupt);
      }
      await pdfrxFlutterInitialize();
      final pdf = switch (source) {
        FileSource(:final path) => await PdfDocument.openFile(
          path,
          passwordProvider: password,
          useProgressiveLoading: true,
        ),
        DescriptorSource() => await PdfDocument.openCustom(
          read: source.read,
          fileSize: source.size,
          maxSizeToCacheOnMemory: _keptInMemory,
          sourceName: label,
          passwordProvider: password,
          useProgressiveLoading: true,
        ),
      };
      return OpenPdf._(pdf, source, label, locked: locked);
    } catch (error) {
      source.close();
      throw switch (error) {
        PdfPasswordException() => const PasswordCancelled(),
        PdfException(errorCode: _unsupportedSecurity) => const DocumentFailure(
          DocumentProblem.unsupported,
        ),
        PdfException() => const DocumentFailure(DocumentProblem.corrupt),
        _ => error,
      };
    }
  }

  /// The top of the first page as a PNG in the shape of a list thumbnail.
  Future<Uint8List?> thumbnail(OpenPdf document) async {
    const width = 216;
    const maxHeight = 284;
    final pages = document._unturned ?? document.pdf.pages;
    final page = await pages.first.ensureLoaded();
    final fullHeight = width * page.height / page.width;
    final image = await page.renderForDisplay(
      width: width,
      height: fullHeight.round().clamp(1, maxHeight),
      fullWidth: width.toDouble(),
      fullHeight: fullHeight,
      priority: PdfPageRenderPriority.low,
    );
    if (image == null) return null;
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }
}

final pdfEngineProvider = Provider<PdfEngine>((ref) => PdfEngine());
