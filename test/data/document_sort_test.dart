import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/documents/document_sort.dart';
import 'package:nizy_pdf/data/documents/document_summary.dart';

void main() {
  DocumentSummary document(
    int id,
    String name, {
    int? size,
    int day = 1,
    DateTime? modified,
  }) => DocumentSummary(
    id: id,
    name: name,
    sizeBytes: size,
    lastOpened: DateTime(2026, 12, day),
    modified: modified,
  );

  final documents = [
    document(1, 'beta.pdf', size: 20, day: 3, modified: DateTime(2025)),
    document(2, 'Alpha.pdf', day: 1),
    document(3, 'gamma report.pdf', size: 10, day: 2, modified: DateTime(2026)),
  ];

  List<int> order(SortField field, {required bool ascending}) => [
    for (final document in DocumentSort(
      field,
      ascending: ascending,
    ).apply(documents))
      document.id,
  ];

  test('sorts by every field in both directions', () {
    expect(order(SortField.lastOpened, ascending: false), [1, 3, 2]);
    expect(order(SortField.lastOpened, ascending: true), [2, 3, 1]);
    expect(order(SortField.name, ascending: true), [2, 1, 3]);
    expect(order(SortField.name, ascending: false), [3, 1, 2]);
  });

  test('files with an unknown value stay last in both directions', () {
    expect(order(SortField.size, ascending: true), [3, 1, 2]);
    expect(order(SortField.size, ascending: false), [1, 3, 2]);
    expect(order(SortField.modified, ascending: true), [1, 3, 2]);
    expect(order(SortField.modified, ascending: false), [3, 1, 2]);
  });

  test('search ignores case and word order', () {
    List<int> find(String query) => [
      for (final document in searchDocuments(documents, query)) document.id,
    ];
    expect(find('ALPHA'), [2]);
    expect(find('report gam'), [3]);
    expect(find('  '), [1, 2, 3]);
    expect(find('delta'), isEmpty);
  });
}
