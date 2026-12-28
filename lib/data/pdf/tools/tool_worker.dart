import 'dart:async';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'images_to_pdf.dart';
import 'pdf_assembly.dart';
import 'pdf_compression.dart';
import 'pdf_source_file.dart';

/// Work on files that are already prepared, away from the UI thread.
sealed class ToolWork {
  const ToolWork(this.target);

  /// Where the new file goes.
  final String target;
}

/// New documents from pages of [sources].
class AssembleWork extends ToolWork {
  const AssembleWork(
    super.target, {
    required this.sources,
    required this.pages,
    this.whole = false,
  });

  final List<String> sources;

  /// Null takes every page of every source in order.
  final List<PageChoice>? pages;

  /// Keeps everything in the document besides the pages.
  final bool whole;
}

class CompressWork extends ToolWork {
  const CompressWork(
    super.target, {
    required this.source,
    required this.quality,
  });

  final String source;
  final PdfQuality quality;
}

class ImagesWork extends ToolWork {
  const ImagesWork(
    super.target, {
    required this.images,
    required this.size,
    required this.orientation,
  });

  final List<String> images;
  final ImagePageSize size;
  final ImagePageOrientation orientation;
}

/// The user stopped the work.
class WorkCancelled implements Exception {
  const WorkCancelled();
}

/// Lets the user stop work that is running.
class WorkStop {
  final _stopped = Completer<void>();

  bool get isStopped => _stopped.isCompleted;
  Future<void> get whenStopped => _stopped.future;

  void stop() {
    if (!isStopped) _stopped.complete();
  }

  void check() {
    if (isStopped) throw const WorkCancelled();
  }
}

/// Runs [work] in its own isolate, which [stop] ends at once. The caller
/// deletes the unfinished file.
///
/// Pictures are decoded by the phone's own decoders. Dart offers those only on
/// the main isolate, where they still run in the background, so the worker
/// sends pictures over and gets pixels back.
Future<void> runToolWork(
  ToolWork work, {
  required WorkStop stop,
  void Function(double done)? onProgress,
}) async {
  stop.check();
  final messages = ReceivePort();
  final finished = Completer<void>();
  void fail(Object error) {
    if (!finished.isCompleted) finished.completeError(error);
  }

  final subscription = messages.listen((message) async {
    switch (message) {
      case final double done:
        onProgress?.call(done);
      case _PictureRequest(:final data, :final longSide, :final reply):
        final pixels = await decodePicture(
          data.materialize().asUint8List(),
          longSide,
        );
        reply.send(pixels == null ? null : _SentPixels(pixels));
      case _Finished(:final error):
        if (error != null) return fail(error);
        if (!finished.isCompleted) finished.complete();
      // The isolate ended without a word, or crashed.
      case null || List<Object?>():
        fail(StateError('The worker stopped'));
    }
  });
  final isolate = await Isolate.spawn(
    _work,
    (work, messages.sendPort),
    onExit: messages.sendPort,
    onError: messages.sendPort,
    debugName: 'pdf-tool',
  );
  unawaited(stop.whenStopped.then((_) => fail(const WorkCancelled())));
  try {
    await finished.future;
  } finally {
    isolate.kill(priority: Isolate.immediate);
    await subscription.cancel();
    messages.close();
  }
}

/// Decodes a picture the right way up, on white, and at most [longSide] long.
/// Null when the phone cannot read it.
Future<Pixels?> decodePicture(Uint8List data, int longSide) async {
  ui.Codec? codec;
  ui.Image? image;
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(data);
    codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        final scale = longSide / max(width, height);
        if (scale >= 1) return const ui.TargetImageSize();
        return ui.TargetImageSize(
          width: max(1, (width * scale).round()),
          height: max(1, (height * scale).round()),
        );
      },
    );
    image = (await codec.getNextFrame()).image;
    final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (pixels == null) return null;
    final rgba = pixels.buffer.asUint8List();
    // Colours are already multiplied by the opacity, so white only has to
    // fill the rest.
    for (var i = 0; i < rgba.length; i += 4) {
      final rest = 255 - rgba[i + 3];
      if (rest == 0) continue;
      rgba[i] += rest;
      rgba[i + 1] += rest;
      rgba[i + 2] += rest;
      rgba[i + 3] = 255;
    }
    return (width: image.width, height: image.height, rgba: rgba);
  } catch (_) {
    // The engine reports damaged pictures with plain exceptions.
    return null;
  } finally {
    image?.dispose();
    codec?.dispose();
  }
}

// Worker isolate

class _PictureRequest {
  const _PictureRequest(this.data, this.longSide, this.reply);

  final TransferableTypedData data;
  final int longSide;
  final SendPort reply;
}

class _SentPixels {
  _SentPixels(Pixels pixels)
    : width = pixels.width,
      height = pixels.height,
      _rgba = TransferableTypedData.fromList([pixels.rgba]);

  final int width;
  final int height;
  final TransferableTypedData _rgba;

  Pixels take() =>
      (width: width, height: height, rgba: _rgba.materialize().asUint8List());
}

class _Finished {
  const _Finished([this.error]);

  final Object? error;
}

Future<void> _work((ToolWork, SendPort) message) async {
  final (work, main) = message;
  Future<Pixels?> decode(Uint8List data, int longSide) async {
    final reply = ReceivePort();
    main.send(
      _PictureRequest(
        TransferableTypedData.fromList([data]),
        longSide,
        reply.sendPort,
      ),
    );
    final answer = await reply.first;
    return answer is _SentPixels ? answer.take() : null;
  }

  var shown = 0.0;
  void progress(double done) {
    if (done - shown < 0.01) return;
    shown = done;
    main.send(done);
  }

  try {
    switch (work) {
      case AssembleWork(:final pages, :final whole):
        await _withSources(work.sources, (sources) {
          return assemblePdf(
            sources: sources,
            pages: pages ?? _everyPage(sources),
            target: work.target,
            whole: whole,
            onProgress: progress,
          );
        });
      case CompressWork(:final source, :final quality):
        await _withSources([source], (sources) {
          final compressor = PdfCompressor(sources.single, quality, decode);
          return assemblePdf(
            sources: sources,
            pages: _everyPage(sources),
            target: work.target,
            whole: true,
            changeStream: compressor.change,
            onProgress: progress,
          );
        });
      case ImagesWork(:final images, :final size, :final orientation):
        await writeImagesPdf(
          images: images,
          target: work.target,
          size: size,
          orientation: orientation,
          decode: decode,
          onProgress: progress,
        );
    }
    main.send(const _Finished());
  } catch (error) {
    main.send(_Finished(error));
  }
}

List<PageChoice> _everyPage(List<PdfSourceFile> sources) => [
  for (final (index, source) in sources.indexed)
    for (var page = 1; page <= source.pages.length; page++)
      PageChoice(index, page),
];

Future<void> _withSources(
  List<String> paths,
  Future<void> Function(List<PdfSourceFile>) action,
) async {
  final sources = <PdfSourceFile>[];
  try {
    for (final path in paths) {
      sources.add(PdfSourceFile.open(path));
    }
    await action(sources);
  } finally {
    for (final source in sources) {
      source.close();
    }
  }
}
