import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'pdf_objects.dart';

/// Writes a new PDF.
///
/// Streams go to the file at once, so that memory does not grow with it. The
/// small objects follow at the end, packed together, which makes documents
/// with many pages clearly smaller. That needs PDF 1.5, from 2003.
class PdfWriter {
  PdfWriter(String path) : _file = File(path).openSync(mode: FileMode.write) {
    _write(latin1.encode('%PDF-1.7\n%\xE2\xE3\xCF\xD3\n'));
  }

  static const _packSize = 100;
  static final _zlib = ZLibCodec(level: 9);

  final RandomAccessFile _file;
  int _position = 0;

  /// Where each object is: at an offset, or at a place in a pack.
  final _places = <({int? offset, int pack, int index})?>[null];
  final _small = <int, Object?>{};

  void _write(List<int> bytes) {
    _file.writeFromSync(bytes);
    _position += bytes.length;
  }

  /// Gives out a number for an object that is written later.
  PdfRef reserve() {
    _places.add(null);
    return PdfRef(_places.length - 1);
  }

  PdfRef add(Object? value) {
    final ref = reserve();
    set(ref, value);
    return ref;
  }

  void set(PdfRef ref, Object? value) => _small[ref.number] = value;

  PdfRef addStream(PdfDict dict, Uint8List data) {
    final ref = reserve();
    writeStream(ref, dict, [data], data.length);
    return ref;
  }

  PdfRef addCompressed(PdfDict dict, List<int> data) => addStream({
    ...dict,
    'Filter': const PdfName('FlateDecode'),
  }, deflate(data));

  static Uint8List deflate(List<int> data) =>
      Uint8List.fromList(_zlib.encode(data));

  void writeStream(
    PdfRef ref,
    PdfDict dict,
    Iterable<Uint8List> data,
    int length,
  ) {
    _places[ref.number] = (offset: _position, pack: 0, index: 0);
    final head = BytesBuilder()..add(latin1.encode('${ref.number} 0 obj\n'));
    writePdfValue(head, {...dict, 'Length': length});
    head.add(latin1.encode('\nstream\n'));
    _write(head.takeBytes());
    data.forEach(_write);
    _write(latin1.encode('\nendstream\nendobj\n'));
  }

  /// Writes what is left and closes the file.
  void finish({required PdfRef root, PdfRef? info}) {
    final numbers = _small.keys.toList();
    for (var start = 0; start < numbers.length; start += _packSize) {
      _writePack(numbers.skip(start).take(_packSize).toList());
    }
    final table = reserve();
    final offset = _position;
    _places[table.number] = (offset: offset, pack: 0, index: 0);
    final rows = ByteData(_places.length * 7);
    for (final (number, place) in _places.indexed) {
      final row = number * 7;
      final at = place?.offset;
      rows.setUint8(row, place == null ? 0 : (at != null ? 1 : 2));
      rows.setUint32(row + 1, at ?? place?.pack ?? 0);
      rows.setUint16(row + 5, place?.index ?? (number == 0 ? 0xffff : 0));
    }
    final packed = deflate(rows.buffer.asUint8List());
    writeStream(
      table,
      {
        'Type': const PdfName('XRef'),
        'Size': _places.length,
        'W': [1, 4, 2],
        'Root': root,
        'Info': info,
        'Filter': const PdfName('FlateDecode'),
      },
      [packed],
      packed.length,
    );
    _write(latin1.encode('startxref\n$offset\n%%EOF\n'));
    _file.closeSync();
  }

  void _writePack(List<int> numbers) {
    final index = StringBuffer();
    final body = BytesBuilder();
    for (final number in numbers) {
      index.write('$number ${body.length} ');
      writePdfValue(body, _small[number]);
      body.addByte(10);
    }
    final head = latin1.encode('$index');
    final pack = addCompressed(
      {
        'Type': const PdfName('ObjStm'),
        'N': numbers.length,
        'First': head.length,
      },
      [...head, ...body.takeBytes()],
    );
    for (final (place, number) in numbers.indexed) {
      _places[number] = (offset: null, pack: pack.number, index: place);
    }
  }

  /// Closes an unfinished file.
  void abandon() {
    try {
      _file.closeSync();
    } on FileSystemException {
      // Closed already.
    }
  }
}
