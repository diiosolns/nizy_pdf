import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/pdf/tools/pdf_filters.dart';
import 'package:nizy_pdf/data/pdf/tools/pdf_objects.dart';
import 'package:nizy_pdf/data/pdf/tools/pdf_source_file.dart';

void main() {
  Object? parse(String text) => PdfParser(latin1.encode(text)).value();
  String write(Object? value) {
    final out = BytesBuilder();
    writePdfValue(out, value);
    return latin1.decode(out.takeBytes());
  }

  test('writes back what it reads', () {
    const text =
        r'<</A 1/B -0.50/C[1 0 R true null (a\)(b)) <0aF>]/D#20 /E'
        '/F<</G 12 0 R>>/H 3 % note\n>>';
    expect(
      write(parse(text)),
      r'<</A 1/B -0.50/C [1 0 R true null (a\)(b)) <0aF>]/D#20 /E'
      '/F <</G 12 0 R>>/H 3>>',
    );
  });

  test('decodes strings', () {
    String decode(String text) =>
        latin1.decode((parse(text)! as PdfString).decode());
    expect(decode(r'(a\(b\)\\ \101\n\7)'), 'a(b)\\ A\n\x07');
    expect(decode('(one\\\ntwo)'), 'onetwo');
    expect(decode('<48 65 6>'), 'He`');
  });

  for (final (name, text) in [
    ('an open dictionary', '<</A 1'),
    ('an open string', '(abc'),
    ('an unknown word', 'hello'),
    ('a key that is not a name', '<<1 2>>'),
    ('endless nesting', '[' * 5000),
  ]) {
    test('refuses $name', () {
      expect(() => parse(text), throwsA(isA<PdfFormatException>()));
    });
  }

  test('numbers never have an exponent', () {
    expect(formatPdfNumber(0.0000001), '0');
    expect(formatPdfNumber(1200), '1200');
    expect(formatPdfNumber(12.5), '12.5');
    expect(formatPdfNumber(-0.25), '-0.25');
  });

  PdfStream stream(PdfDict dict, List<int> data) {
    final bytes = Uint8List.fromList(data);
    return PdfStream(
      dict,
      (at, count) => Uint8List.sublistView(bytes, at, at + count),
      bytes.length,
    );
  }

  test('undoes filters one after the other', () {
    // "Man " in ASCII85 is 9jqo^.
    final result = undoFilters(
      stream({
        'Filter': const [PdfName('ASCII85Decode'), PdfName('DCTDecode')],
      }, latin1.encode('9jqo^9j~>')),
    )!;
    expect(latin1.decode(result.data), 'Man M');
    expect(result.left, ['DCTDecode']);
  });

  test('undoes the row filters of PNG', () {
    final packed = ZLibCodec().encode([0, 1, 2, 1, 5, 5, 2, 1, 1, 4, 1, 1]);
    final result = undoFilters(
      stream({
        'Filter': const PdfName('FlateDecode'),
        'DecodeParms': {'Predictor': 15, 'Columns': 2},
      }, packed),
    )!;
    expect(result.data, [1, 2, 5, 10, 6, 11, 7, 12]);
  });

  test('stops before a small stream fills the memory', () {
    final bomb = ZLibCodec().encode(Uint8List(5 << 20));
    final packed = stream({'Filter': const PdfName('FlateDecode')}, bomb);
    expect(undoFilters(packed, limit: 1 << 20), isNull);
    expect(undoFilters(packed)!.data.length, 5 << 20);
  });

  test('damaged data is refused', () {
    final damaged = stream({'Filter': const PdfName('FlateDecode')}, [1, 2, 3]);
    expect(undoFilters(damaged), isNull);
  });
}
