import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'pdf_objects.dart';

/// A numbered object that carries data.
class PdfStream {
  PdfStream(this.dict, this._read, this.length);

  final PdfDict dict;
  final int length;
  final Uint8List Function(int offset, int count) _read;

  static const _chunk = 1 << 18;

  Uint8List readAll() => _read(0, length);

  Iterable<Uint8List> chunks() sync* {
    for (var at = 0; at < length; at += _chunk) {
      yield _read(at, min(_chunk, length - at));
    }
  }
}

/// A page with everything it inherits from the page tree.
class PdfSourcePage {
  const PdfSourcePage(this.number, this.dict);

  final int number;
  final PdfDict dict;

  int get rotation => pdfNumber(dict['Rotate']).round();

  /// The longer side in points.
  double longSide(Object? Function(Object?) resolve) {
    final box = resolve(dict['CropBox']) ?? resolve(dict['MediaBox']);
    if (box is! List<Object?> || box.length != 4) return 842;
    final [left, bottom, right, top] = [
      for (final side in box) pdfNumber(resolve(side)),
    ];
    return max((right - left).abs(), (top - bottom).abs());
  }
}

/// Reads the objects of a PDF that PDFium has just saved.
///
/// PDFium repairs damaged files, removes the password, and always writes a
/// plain table of objects without object streams. That leaves a small part of
/// the PDF format to understand here, whatever the original looked like.
class PdfSourceFile {
  PdfSourceFile._(this._file, this._size);

  factory PdfSourceFile.open(String path) {
    final file = File(path).openSync();
    try {
      return PdfSourceFile._(file, file.lengthSync()).._readTable();
    } catch (_) {
      file.closeSync();
      rethrow;
    }
  }

  static const _inherited = ['Resources', 'MediaBox', 'CropBox', 'Rotate'];

  final RandomAccessFile _file;
  final int _size;
  final _offsets = <int, int>{};

  /// Where the object that starts at an offset has ended at the latest.
  late final List<int> _starts;
  late final PdfDict trailer;
  late final PdfDict root = _dict(trailer['Root'], 'no document root');

  /// Numbers of all page tree nodes that are not pages.
  final treeNodes = <int>{};
  late final List<PdfSourcePage> pages = _readPages();

  int get objectCount => _offsets.length;

  void close() => _file.closeSync();

  Uint8List _read(int offset, int count) {
    if (offset < 0 || count < 0 || offset + count > _size) {
      throw const PdfFormatException('outside the file');
    }
    _file.setPositionSync(offset);
    return _file.readSync(count);
  }

  void _readTable() {
    final tailSize = min(1024, _size);
    final tail = _read(_size - tailSize, tailSize);
    final marker = String.fromCharCodes(tail).lastIndexOf('startxref');
    if (marker < 0) throw const PdfFormatException('no object table');
    final start = PdfParser(tail, marker + 9).integer();
    final table = PdfParser(_read(start, _size - start))..expect('xref');
    while (true) {
      final before = table.position;
      final first = int.tryParse(table.token());
      if (first == null) {
        table.position = before;
        break;
      }
      final count = table.integer();
      for (var number = first; number < first + count; number++) {
        final offset = table.integer();
        table.integer();
        if (table.token() == 'n') _offsets[number] = offset;
      }
    }
    table.expect('trailer');
    final value = table.value();
    if (value is! PdfDict) throw const PdfFormatException('no trailer');
    trailer = value;
    _starts = [..._offsets.values, start]..sort();
  }

  int _endOf(int offset) {
    var low = 0;
    var high = _starts.length;
    while (low < high) {
      final middle = (low + high) >> 1;
      if (_starts[middle] <= offset) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return low < _starts.length ? _starts[low] : _size;
  }

  /// The value of an object: any PDF value, or a [PdfStream].
  Object? object(int number) {
    final offset = _offsets[number];
    if (offset == null) return null;
    final span = _endOf(offset) - offset;
    // Most of a big object is stream data that is not needed yet.
    var size = min(span, 1 << 13);
    while (true) {
      final parser = PdfParser(_read(offset, size));
      try {
        return _parseObject(parser, number, offset);
      } on PdfFormatException {
        if (size == span) rethrow;
        size = min(span, size * 8);
      }
    }
  }

  Object? _parseObject(PdfParser parser, int number, int offset) {
    if (parser.integer() != number) {
      throw const PdfFormatException('wrong object');
    }
    parser
      ..integer()
      ..expect('obj');
    final value = parser.value();
    final next = parser.token();
    if (next == 'endobj') return value;
    if (next != 'stream' || value is! PdfDict) {
      throw const PdfFormatException('object without an end');
    }
    final bytes = parser.bytes;
    var at = parser.position;
    if (at + 2 > bytes.length) {
      throw const PdfFormatException('unexpected end');
    }
    if (bytes[at] == 13) at++;
    if (bytes[at] == 10) at++;
    final length = resolve(value['Length']);
    if (length is! int) throw const PdfFormatException('stream length');
    final start = offset + at;
    if (length < 0 || start + length > _size) {
      throw const PdfFormatException('outside the file');
    }
    return PdfStream(value, (at, count) => _read(start + at, count), length);
  }

  /// Follows a reference, or returns the value itself.
  Object? resolve(Object? value) {
    for (var steps = 0; value is PdfRef; steps++) {
      if (steps > 20) throw const PdfFormatException('circular reference');
      value = object(value.number);
    }
    return value;
  }

  PdfDict _dict(Object? value, String problem) {
    final dict = resolve(value);
    return dict is PdfDict ? dict : throw PdfFormatException(problem);
  }

  List<PdfSourcePage> _readPages() {
    final pages = <PdfSourcePage>[];
    final seen = <int>{};
    final waiting = <(Object?, PdfDict)>[(root['Pages'], const {})];
    while (waiting.isNotEmpty) {
      final (reference, inherited) = waiting.removeLast();
      if (reference is! PdfRef || !seen.add(reference.number)) continue;
      final node = resolve(reference);
      if (node is! PdfDict) continue;
      final passedOn = {
        ...inherited,
        for (final key in _inherited)
          if (node[key] != null) key: node[key],
      };
      if (resolve(node['Kids']) case final List<Object?> kids) {
        treeNodes.add(reference.number);
        waiting.addAll([for (final kid in kids.reversed) (kid, passedOn)]);
      } else {
        pages.add(PdfSourcePage(reference.number, {...passedOn, ...node}));
      }
    }
    return pages;
  }
}
