import '../../data/pdf/pdf_engine.dart';
import '../../data/pdf/tools/images_to_pdf.dart';
import '../../data/pdf/tools/pdf_assembly.dart';
import '../../data/pdf/tools/pdf_compression.dart';
import '../../data/tools/pdf_tool.dart';
import '../../data/tools/tool_runner.dart';
import '../../l10n/app_localizations.dart';
import 'page_ranges.dart';

final _ending = RegExp(r'\.pdf$', caseSensitive: false);

String _base(String name) => name.replaceFirst(_ending, '');

/// What the settings of a tool screen mean as work.
class ToolJobs {
  const ToolJobs(this._l10n);

  final AppLocalizations _l10n;

  ToolJob merge(List<OpenPdf> sources, String firstName) => ToolJob(
    tool: PdfTool.merge,
    sources: sources,
    files: [
      PlannedFile(
        name: '${_l10n.nameMerged(_base(firstName))}.pdf',
        pageCount: sources.fold(0, (sum, source) => sum + source.pageCount),
        work: (sources, target) =>
            AssembleWork(target, sources: sources, pages: null),
      ),
    ],
  );

  /// One file for each range.
  ToolJob split(OpenPdf source, String name, List<PageRange> ranges) => ToolJob(
    tool: PdfTool.split,
    sources: [source],
    files: [
      for (final range in ranges)
        _pages(
          _l10n.namePages(
            _base(name),
            _l10n.pageSpan(range.last - range.first + 1, formatRange(range)),
          ),
          [for (var page = range.first; page <= range.last; page++) page],
        ),
    ],
  );

  ToolJob extract(OpenPdf source, String name, Set<int> pages) => ToolJob(
    tool: PdfTool.extract,
    sources: [source],
    files: [_pages(_l10n.nameExtracted(_base(name)), pages.toList()..sort())],
  );

  ToolJob remove(OpenPdf source, String name, Set<int> pages) => ToolJob(
    tool: PdfTool.remove,
    sources: [source],
    files: [
      _pages(_l10n.nameRemoved(_base(name)), [
        for (var page = 1; page <= source.pageCount; page++)
          if (!pages.contains(page)) page,
      ]),
    ],
  );

  ToolJob rotate(OpenPdf source, String name, Set<int> pages, int turns) =>
      ToolJob(
        tool: PdfTool.rotate,
        sources: [source],
        files: [
          PlannedFile(
            name: '${_l10n.nameRotated(_base(name))}.pdf',
            pageCount: source.pageCount,
            work: (sources, target) => AssembleWork(
              target,
              sources: sources,
              whole: true,
              pages: [
                for (var page = 1; page <= source.pageCount; page++)
                  PageChoice(0, page, turns: pages.contains(page) ? turns : 0),
              ],
            ),
          ),
        ],
      );

  ToolJob compress(OpenPdf source, String name, PdfQuality quality) => ToolJob(
    tool: PdfTool.compress,
    sources: [source],
    mustShrink: true,
    files: [
      PlannedFile(
        name: '${_l10n.nameCompressed(_base(name))}.pdf',
        pageCount: source.pageCount,
        work: (sources, target) =>
            CompressWork(target, source: sources.single, quality: quality),
      ),
    ],
  );

  ToolJob images(
    List<String> images,
    ImagePageSize size,
    ImagePageOrientation orientation,
  ) => ToolJob(
    tool: PdfTool.images,
    images: images,
    files: [
      PlannedFile(
        name: '${_l10n.imagesFileName}.pdf',
        pageCount: images.length,
        work: (_, target) => ImagesWork(
          target,
          images: images,
          size: size,
          orientation: orientation,
        ),
      ),
    ],
  );

  static PlannedFile _pages(String name, List<int> pages) => PlannedFile(
    name: '$name.pdf',
    pageCount: pages.length,
    work: (sources, target) => AssembleWork(
      target,
      sources: sources,
      pages: [for (final page in pages) PageChoice(0, page)],
    ),
  );
}
