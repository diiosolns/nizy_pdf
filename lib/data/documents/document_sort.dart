import 'document_summary.dart';

enum SortField { lastOpened, name, size, modified }

class DocumentSort {
  const DocumentSort(this.field, {required this.ascending});

  static const standard = DocumentSort(SortField.lastOpened, ascending: false);

  final SortField field;
  final bool ascending;

  /// Files without the value stay at the end in both directions.
  List<DocumentSummary> apply(Iterable<DocumentSummary> documents) =>
      documents.toList()..sort((a, b) {
        final order = switch (field) {
          SortField.lastOpened => _compare(a.lastOpened, b.lastOpened),
          SortField.name => _compare(_key(a), _key(b)),
          SortField.size => _compare<num>(a.sizeBytes, b.sizeBytes),
          SortField.modified => _compare(a.modified, b.modified),
        };
        if (order != 0) return order;
        final byName = _key(a).compareTo(_key(b));
        return byName != 0 ? byName : a.id.compareTo(b.id);
      });

  static String _key(DocumentSummary document) => document.name.toLowerCase();

  int _compare<T extends Comparable<T>>(T? a, T? b) {
    if (a == null || b == null) {
      return a == b ? 0 : (a == null ? 1 : -1);
    }
    return ascending ? a.compareTo(b) : b.compareTo(a);
  }

  @override
  bool operator ==(Object other) =>
      other is DocumentSort &&
      other.field == field &&
      other.ascending == ascending;

  @override
  int get hashCode => Object.hash(field, ascending);
}

/// Documents whose name has every word of [query], in any order.
List<DocumentSummary> searchDocuments(
  Iterable<DocumentSummary> documents,
  String query,
) {
  final words = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((word) => word.isEmpty);
  return [
    for (final document in documents)
      if (words.every(document.name.toLowerCase().contains)) document,
  ];
}
