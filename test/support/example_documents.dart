import 'package:nizy_pdf/data/documents/document_summary.dart';

/// Example data for tests and design screenshots. Never import this from lib/.
final exampleNow = DateTime(2026, 12, 27, 9);

DocumentSummary _document(
  int id,
  String name,
  int sizeBytes,
  int pages,
  DateTime opened, {
  int? currentPage,
  bool favourite = false,
  bool available = true,
}) => DocumentSummary(
  id: id,
  name: name,
  sizeBytes: sizeBytes,
  pageCount: pages,
  lastOpened: opened,
  currentPage: currentPage,
  isFavourite: favourite,
  isAvailable: available,
);

final exampleContinue = _document(
  1,
  'Business plan 2027.pdf',
  2100000,
  24,
  exampleNow,
  currentPage: 12,
);

final exampleRecent = [
  _document(2, 'School fees 2027.pdf', 320000, 2, exampleNow, favourite: true),
  _document(3, 'Tenancy agreement.pdf', 1400000, 9, DateTime(2026, 12, 26)),
  _document(4, 'Mwongozo wa mtumiaji.pdf', 5800000, 64, DateTime(2026, 12, 22)),
  _document(5, 'Site drawings.pdf', 780000, 1, exampleNow, available: false),
  _document(6, 'Katiba ya kikundi.pdf', 780000, 18, DateTime(2025, 12, 12)),
];
