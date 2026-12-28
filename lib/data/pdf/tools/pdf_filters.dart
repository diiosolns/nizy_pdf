import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'pdf_objects.dart';
import 'pdf_source_file.dart';

/// The filters of a stream by name, first one first.
List<String> filtersOf(PdfDict dict) => switch (dict['Filter']) {
  PdfName(:final value) => [value],
  final List<Object?> list => [
    for (final item in list) item is PdfName ? item.value : '',
  ],
  null => const [],
  _ => const [''],
};

/// The parameters of filter number [index], if it has any.
PdfDict filterParameters(PdfDict dict, int index) {
  final all = dict['DecodeParms'];
  final own = all is List<Object?> ? all.elementAtOrNull(index) : all;
  return own is PdfDict ? own : const {};
}

/// Undoes the filters that store data without loss, up to the first other one.
/// Null when the data is damaged or larger than [limit].
({Uint8List data, List<String> left})? undoFilters(
  PdfStream stream, {
  int limit = 200 << 20,
}) {
  final filters = filtersOf(stream.dict);
  Uint8List? data = stream.readAll();
  var done = 0;
  for (; done < filters.length; done++) {
    final filter = filters[done];
    if (filter == 'FlateDecode' || filter == 'Fl') {
      data = _inflate(data!, limit);
      if (data == null) return null;
      data = _undoPredictor(data, filterParameters(stream.dict, done));
    } else if (filter == 'ASCII85Decode' || filter == 'A85') {
      data = _decodeAscii85(data!);
    } else {
      break;
    }
    if (data == null) return null;
  }
  return (data: data!, left: filters.sublist(done));
}

/// Stops at [limit], because a small file can unpack to gigabytes.
Uint8List? _inflate(Uint8List data, int limit) {
  final filter = RawZLibFilter.inflateFilter();
  final out = BytesBuilder(copy: false);
  const step = 1 << 16;
  // Returns false once there is too much.
  bool collect({required bool last}) {
    while (true) {
      final part = filter.processed(flush: last);
      if (part == null) return true;
      out.add(part);
      if (out.length > limit) return false;
    }
  }

  try {
    for (var at = 0; at < data.length; at += step) {
      filter.process(data, at, min(at + step, data.length));
      if (!collect(last: false)) return null;
    }
    if (!collect(last: true)) return null;
  } on FormatException {
    return null;
  }
  return out.takeBytes();
}

Uint8List? _undoPredictor(Uint8List data, PdfDict parameters) {
  final predictor = parameters['Predictor'] ?? 1;
  if (predictor == 1) return data;
  // The TIFF kind (2) is rare.
  if (predictor is! int || predictor < 10) return null;
  final colors = parameters['Colors'] ?? 1;
  final bits = parameters['BitsPerComponent'] ?? 8;
  final columns = parameters['Columns'] ?? 1;
  if (colors is! int || bits is! int || columns is! int) return null;
  if (colors < 1 || bits < 1 || columns < 1 || columns > 1 << 24) return null;
  final width = (columns * colors * bits + 7) ~/ 8;
  final back = max(1, colors * bits ~/ 8);
  final rows = data.length ~/ (width + 1);
  final out = Uint8List(rows * width);
  for (var row = 0; row < rows; row++) {
    final from = row * (width + 1) + 1;
    final to = row * width;
    final kind = data[from - 1];
    for (var i = 0; i < width; i++) {
      final left = i >= back ? out[to + i - back] : 0;
      final up = row > 0 ? out[to + i - width] : 0;
      final corner = row > 0 && i >= back ? out[to + i - width - back] : 0;
      out[to + i] =
          data[from + i] +
          switch (kind) {
            1 => left,
            2 => up,
            3 => (left + up) >> 1,
            4 => _paeth(left, up, corner),
            _ => 0,
          };
    }
  }
  return out;
}

int _paeth(int left, int up, int corner) {
  final guess = left + up - corner;
  final toLeft = (guess - left).abs();
  final toUp = (guess - up).abs();
  final toCorner = (guess - corner).abs();
  if (toLeft <= toUp && toLeft <= toCorner) return left;
  return toUp <= toCorner ? up : corner;
}

Uint8List? _decodeAscii85(Uint8List data) {
  final out = BytesBuilder();
  var value = 0;
  var count = 0;
  for (final byte in data) {
    if (byte == 0x7e) break;
    if (byte == 0x7a && count == 0) {
      out.add(const [0, 0, 0, 0]);
      continue;
    }
    if (byte < 0x21) continue;
    if (byte > 0x75) return null;
    value = value * 85 + byte - 0x21;
    if (++count == 5) {
      for (var shift = 24; shift >= 0; shift -= 8) {
        out.addByte(value >> shift & 0xff);
      }
      value = count = 0;
    }
  }
  if (count > 1) {
    for (var i = count; i < 5; i++) {
      value = value * 85 + 84;
    }
    for (var i = 0; i < count - 1; i++) {
      out.addByte(value >> (24 - 8 * i) & 0xff);
    }
  }
  return out.takeBytes();
}
