import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<void> close() async {
    await pdf.dispose();
    _source.close();
  }
}

/// PDFium, through pdfrx.
class PdfEngine {
  static const _unsupportedSecurity = 5;
  static var _opened = 0;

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
    final page = await document.pdf.pages.first.ensureLoaded();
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
