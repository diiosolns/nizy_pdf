/// Why a document could not be opened or changed. Holds no file name or path,
/// so it is safe to log.
enum DocumentProblem {
  /// Moved, deleted, or on storage that is not attached.
  notFound,

  /// The app that owns the file withdrew access.
  accessLost,

  /// Damaged, empty, or not a PDF.
  corrupt,

  /// Protected in a way the PDF engine does not know.
  unsupported,
  lowStorage,

  /// The phone has no printing, or cannot print this file.
  cannotPrint,
  unknown,
}

class DocumentFailure implements Exception {
  const DocumentFailure(this.problem);

  final DocumentProblem problem;

  @override
  String toString() => 'DocumentFailure(${problem.name})';
}
