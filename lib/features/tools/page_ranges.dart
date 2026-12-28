/// A run of pages, both ends included and counted from 1.
typedef PageRange = ({int first, int last});

final _part = RegExp(r'^(\d{1,6})(?:\s*[-–—]\s*(\d{1,6}))?$');

/// Reads `1-3, 7`. Null when anything is not a page from 1 to [pageCount], and
/// empty when nothing was typed.
List<PageRange>? parsePageRanges(String text, int pageCount) {
  final ranges = <PageRange>[];
  for (final part in text.split(RegExp('[,;]'))) {
    final trimmed = part.trim();
    if (trimmed.isEmpty) continue;
    final match = _part.firstMatch(trimmed);
    if (match == null) return null;
    final first = int.parse(match[1]!);
    final last = int.parse(match[2] ?? match[1]!);
    if (first < 1 || last < first || last > pageCount) return null;
    ranges.add((first: first, last: last));
  }
  return ranges;
}

/// Writes [pages] as short as possible, such as `1-3, 7`.
String formatPages(Iterable<int> pages) {
  final sorted = pages.toSet().toList()..sort();
  final parts = <String>[];
  for (var i = 0; i < sorted.length; i++) {
    final first = sorted[i];
    while (i + 1 < sorted.length && sorted[i + 1] == sorted[i] + 1) {
      i++;
    }
    parts.add(formatRange((first: first, last: sorted[i])));
  }
  return parts.join(', ');
}

String formatRange(PageRange range) => range.first == range.last
    ? '${range.first}'
    : '${range.first}-${range.last}';

/// Runs of [size] pages. The last one may be shorter.
List<PageRange> rangesOf(int size, int pageCount) => [
  for (var first = 1; first <= pageCount; first += size)
    (
      first: first,
      last: first + size - 1 > pageCount ? pageCount : first + size - 1,
    ),
];
