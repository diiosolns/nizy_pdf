/// What a list needs to know about one document.
class DocumentSummary {
  const DocumentSummary({
    required this.id,
    required this.name,
    required this.lastOpened,
    this.sizeBytes,
    this.modified,
    this.pageCount,
    this.currentPage,
    this.thumbnailPath,
    this.isFavourite = false,
    this.isAvailable = true,
    this.isLocked = false,
    this.isPrivateCopy = false,
    this.isGenerated = false,
    this.inHistory = true,
  });

  final int id;
  final String name;
  final DateTime lastOpened;

  /// Some cloud providers do not tell.
  final int? sizeBytes;

  /// Many providers do not tell.
  final DateTime? modified;

  /// Unknown until the document has been opened once.
  final int? pageCount;

  /// Counted from 1.
  final int? currentPage;
  final String? thumbnailPath;
  final bool isFavourite;

  /// False when the file was moved, deleted or its permission was withdrawn.
  final bool isAvailable;

  /// Opening it needs a password.
  final bool isLocked;

  /// The app keeps its own copy, because it cannot return to the original.
  final bool isPrivateCopy;

  /// Made by one of the tools.
  final bool isGenerated;
  final bool inHistory;

  /// Started, but not read to the last page.
  bool get isUnfinished =>
      isAvailable && (currentPage ?? 1) > 1 && currentPage! < (pageCount ?? 0);
}
