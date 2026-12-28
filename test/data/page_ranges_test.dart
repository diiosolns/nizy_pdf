import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/features/tools/page_ranges.dart';

void main() {
  test('reads single pages and ranges in any spacing', () {
    expect(parsePageRanges('1-3, 7', 9), [
      (first: 1, last: 3),
      (first: 7, last: 7),
    ]);
    expect(parsePageRanges(' 2 – 4 ;9,', 9), [
      (first: 2, last: 4),
      (first: 9, last: 9),
    ]);
    expect(parsePageRanges('', 9), isEmpty);
  });

  for (final text in [
    '0',
    '10',
    '3-2',
    '1-10',
    'a',
    '1-',
    '-2',
    '1 2',
    '1-2-3',
  ]) {
    test('refuses "$text"', () => expect(parsePageRanges(text, 9), isNull));
  }

  test('writes pages as short as possible', () {
    expect(formatPages({7, 2, 1, 3, 9, 10}), '1-3, 7, 9-10');
    expect(formatPages({}), '');
  });

  test('cuts into equal runs with a shorter last one', () {
    expect(rangesOf(2, 5).map(formatRange), ['1-2', '3-4', '5']);
    expect(rangesOf(1, 3).map(formatRange), ['1', '2', '3']);
  });
}
