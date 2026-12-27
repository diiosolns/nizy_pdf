/// What a list needs to know about one document.
class DocumentSummary {
  const DocumentSummary({
    required this.id,
    required this.name,
    required this.sizeBytes,
    required this.lastOpened,
    this.pageCount,
    this.currentPage,
    this.isFavourite = false,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final int sizeBytes;
  final DateTime lastOpened;

  /// Unknown until the document has been opened once.
  final int? pageCount;

  /// Counted from 1.
  final int? currentPage;
  final bool isFavourite;

  /// False when the file was moved, deleted or its permission was withdrawn.
  final bool isAvailable;
}
