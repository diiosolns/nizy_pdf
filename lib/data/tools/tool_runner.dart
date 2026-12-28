import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart' show PdfDocumentSaveCancellationToken;

import '../documents/document_access.dart';
import '../documents/document_failure.dart';
import '../documents/document_repository.dart';
import '../documents/document_source.dart';
import '../pdf/pdf_engine.dart';
import '../pdf/tools/images_to_pdf.dart';
import '../pdf/tools/pdf_objects.dart';
import '../pdf/tools/tool_worker.dart';
import 'pdf_tool.dart';

export '../pdf/tools/tool_worker.dart'
    show AssembleWork, CompressWork, ImagesWork, WorkCancelled, WorkStop;

/// One file that a job makes.
class PlannedFile {
  const PlannedFile({
    required this.name,
    required this.pageCount,
    required this.work,
  });

  final String name;

  /// Checked in the finished file.
  final int pageCount;

  /// [sources] are plain copies of the job's sources, in the same order.
  final ToolWork Function(List<String> sources, String target) work;
}

class ToolJob {
  const ToolJob({
    required this.tool,
    required this.files,
    this.sources = const [],
    this.images = const [],
    this.mustShrink = false,
  });

  final PdfTool tool;
  final List<PlannedFile> files;
  final List<OpenPdf> sources;
  final List<String> images;

  /// Keeps the result only when it is smaller than the source.
  final bool mustShrink;
}

class ToolResult {
  const ToolResult({
    required this.documents,
    required this.sizeBefore,
    required this.sizeAfter,
  });

  /// The new files, as documents the app can open.
  final List<int> documents;
  final int sizeBefore;
  final int sizeAfter;
}

/// The file cannot be made smaller this way. Nothing was saved.
class NotSmaller implements Exception {
  const NotSmaller();
}

/// Carries out the tools. Sources are only read.
///
/// Every step works in a folder of its own, which is deleted at the end
/// whatever happens. Finished files leave it only after they were opened and
/// checked.
class ToolRunner {
  ToolRunner({
    required this._documents,
    required this._access,
    required this._engine,
    required this.working,
  });

  final DocumentRepository _documents;
  final DocumentAccess _access;
  final PdfEngine _engine;
  final Directory working;

  static const _spareSpace = 20 * 1000 * 1000;

  /// A smaller saving than this is not worth a second file.
  static const _leastSaving = 0.01;

  /// Deletes what an interrupted run left behind. Only for the start of the
  /// app, before any job.
  Future<void> cleanUp() async {
    try {
      await working.delete(recursive: true);
    } on FileSystemException {
      // Nothing there.
    }
  }

  /// Throws [DocumentFailure], [NotSmaller], [UnreadableImage] or
  /// [WorkCancelled].
  Future<ToolResult> run(
    ToolJob job, {
    required WorkStop stop,
    void Function(double done)? onProgress,
  }) async {
    Directory? folder;
    try {
      await working.create(recursive: true);
      final sizeBefore = await _sizeOf(job);
      await _checkSpace(2 * sizeBefore);
      folder = await working.createTemp('job-');
      return await _run(job, folder.path, sizeBefore, stop, onProgress);
    } catch (error) {
      if (stop.isStopped) throw const WorkCancelled();
      throw await _explain(error);
    } finally {
      try {
        await folder?.delete(recursive: true);
      } on FileSystemException {
        // The next start tries again.
      }
    }
  }

  Future<ToolResult> _run(
    ToolJob job,
    String folder,
    int sizeBefore,
    WorkStop stop,
    void Function(double done)? onProgress,
  ) async {
    // Preparing the sources is quick next to the rest, but not free.
    const forSources = 0.2;
    final sources = <String>[];
    final cancellation = PdfDocumentSaveCancellationToken();
    unawaited(stop.whenStopped.then((_) => cancellation.cancel()));
    for (final (index, source) in job.sources.indexed) {
      final path = p.join(folder, 'source-$index.pdf');
      await source.writeUnlocked(path, cancellation: cancellation);
      stop.check();
      sources.add(path);
      onProgress?.call(forSources * (index + 1) / job.sources.length);
    }

    final start = job.sources.isEmpty ? 0.0 : forSources;
    final finished = <NewOutput>[];
    final thumbnails = <Uint8List?>[];
    var sizeAfter = 0;
    for (final (index, file) in job.files.indexed) {
      final path = p.join(folder, 'result-$index.pdf');
      void report(double done) => onProgress?.call(
        min(1, start + (1 - start) * (index + done) / job.files.length),
      );
      await runToolWork(
        file.work(sources, path),
        stop: stop,
        onProgress: report,
      );
      report(1);
      thumbnails.add(await _check(path, file.pageCount));
      stop.check();
      sizeAfter += await File(path).length();
      finished.add((path: path, name: file.name, pageCount: file.pageCount));
    }
    if (job.mustShrink && sizeAfter > sizeBefore * (1 - _leastSaving)) {
      throw const NotSmaller();
    }

    final documents = await _documents.addOutputs(job.tool, finished);
    for (final (index, id) in documents.indexed) {
      if (thumbnails[index] case final png?) {
        await _documents.saveThumbnail(id, png);
      }
    }
    return ToolResult(
      documents: documents,
      sizeBefore: sizeBefore,
      sizeAfter: sizeAfter,
    );
  }

  static Future<int> _sizeOf(ToolJob job) async {
    var size = 0;
    for (final source in job.sources) {
      size += source.sizeBytes;
    }
    for (final image in job.images) {
      size += await File(image).length();
    }
    return size;
  }

  Future<void> _checkSpace(int needed) async {
    final free = await _access.freeSpace(working.path);
    if (free != null && free < needed + _spareSpace) {
      throw const DocumentFailure(DocumentProblem.lowStorage);
    }
  }

  /// Opens the finished file as the reader would and draws its first page.
  Future<Uint8List?> _check(String path, int pageCount) async {
    final document = await _engine.open(
      FileSource(path),
      askPassword: () async => null,
    );
    try {
      if (document.pageCount != pageCount) {
        throw const PdfFormatException('wrong number of pages');
      }
      return await _engine.thumbnail(document);
    } finally {
      await document.close();
    }
  }

  Future<Object> _explain(Object error) async {
    if (error is DocumentFailure ||
        error is NotSmaller ||
        error is UnreadableImage) {
      return error;
    }
    // PDFium does not say that the storage ran full.
    final free = await _access.freeSpace(working.path);
    if (free != null && free < _spareSpace) {
      return const DocumentFailure(DocumentProblem.lowStorage);
    }
    return DocumentFailure(
      error is PdfFormatException || error is RangeError
          ? DocumentProblem.corrupt
          : DocumentProblem.unknown,
    );
  }
}

/// Overridden in `main` once the folders are known.
final toolRunnerProvider = Provider<ToolRunner>(
  (ref) => throw UnimplementedError('toolRunnerProvider not set'),
);
