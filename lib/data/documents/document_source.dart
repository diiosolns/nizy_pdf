import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:ffi/ffi.dart';

import 'document_failure.dart';

typedef _ReadAtC = IntPtr Function(Int, Pointer<Uint8>, Size, Int64);
typedef _ReadAt = int Function(int, Pointer<Uint8>, int, int);

/// The 64-bit version by name, because `pread` takes a 32-bit offset on 32-bit
/// Android phones. Only Android hands out descriptors; Linux runs the tests.
final _readAt = DynamicLibrary.process().lookupFunction<_ReadAtC, _ReadAt>(
  'pread64',
  isLeaf: true,
);
final _close = DynamicLibrary.process()
    .lookupFunction<Int Function(Int), int Function(int)>('close');

/// An open document that can be read from any position.
sealed class DocumentSource {
  const DocumentSource();

  int get size;

  /// Must be called once, also after an error.
  void close();

  /// SHA-256 of the whole file, calculated away from the UI thread.
  Future<String> fingerprint();
}

/// A file with a path the app may read.
class FileSource extends DocumentSource {
  FileSource(this.path, {this._onClose});

  final String path;
  final void Function()? _onClose;

  @override
  int get size {
    try {
      return File(path).lengthSync();
    } on FileSystemException {
      throw const DocumentFailure(DocumentProblem.notFound);
    }
  }

  @override
  void close() => _onClose?.call();

  @override
  Future<String> fingerprint() => _hashFile(path);
}

// Top level, so the isolate message does not capture a source and its callback.
Future<String> _hashFile(String path) => Isolate.run(
  () async => (await sha256.bind(File(path).openRead()).first).toString(),
);

/// A file descriptor from Android's `ContentResolver`, owned by this object.
class DescriptorSource extends DocumentSource {
  DescriptorSource(this._descriptor, this.size);

  int _descriptor;

  @override
  final int size;

  /// What is read in one go, so that a large part does not stop the screen.
  static const _piece = 256 * 1024;

  /// Fills [buffer] from [position]. Returns the number of bytes read, or -1.
  FutureOr<int> read(Uint8List buffer, int position, int length) =>
      length > _piece
      ? _readInPieces(buffer, position, length)
      : _read(buffer, position, length);

  int _read(Uint8List buffer, int position, int length) =>
      _descriptor < 0 ? -1 : _readFully(_descriptor, buffer, position, length);

  Future<int> _readInPieces(Uint8List buffer, int position, int length) async {
    var done = 0;
    while (done < length) {
      final wanted = min(_piece, length - done);
      final part = Uint8List.sublistView(buffer, done, done + wanted);
      // The document may be closed during the pauses.
      final count = _read(part, position + done, wanted);
      if (count < 0) return -1;
      done += count;
      if (count < wanted) break;
      await Future<void>.delayed(Duration.zero);
    }
    return done;
  }

  @override
  void close() {
    if (_descriptor < 0) return;
    _close(_descriptor);
    _descriptor = -1;
  }

  @override
  Future<String> fingerprint() => _hashDescriptor(_descriptor, size);
}

Future<String> _hashDescriptor(int descriptor, int size) => Isolate.run(() {
  late Digest digest;
  final sink = sha256.startChunkedConversion(
    ChunkedConversionSink.withCallback((digests) => digest = digests.single),
  );
  final block = Uint8List(256 * 1024);
  for (var position = 0; position < size;) {
    final count = _readFully(descriptor, block, position, block.length);
    if (count <= 0) throw const DocumentFailure(DocumentProblem.accessLost);
    sink.add(Uint8List.sublistView(block, 0, count));
    position += count;
  }
  sink.close();
  return digest.toString();
});

int _readFully(int descriptor, Uint8List buffer, int position, int length) {
  final native = malloc<Uint8>(length);
  try {
    var done = 0;
    while (done < length) {
      final count = _readAt(
        descriptor,
        native + done,
        length - done,
        position + done,
      );
      if (count < 0) return -1;
      if (count == 0) break;
      done += count;
    }
    buffer.setRange(0, done, native.asTypedList(done));
    return done;
  } finally {
    malloc.free(native);
  }
}
