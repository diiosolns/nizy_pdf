import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../app/theme/app_theme.dart';
import '../../core/format/document_format.dart';
import '../../core/widgets/page_thumbnail.dart';
import '../../data/pdf/pdf_engine.dart';
import '../../l10n/app_localizations.dart';
import 'tool_files.dart';

String toolFileDetails(ToolFile file, AppLocalizations l10n) => [
  l10n.pageCount(file.pdf.pageCount),
  formatFileSize(file.pdf.sizeBytes, l10n.localeName),
].join(' · ');

/// The first page of an open document, as small as in a list.
class FirstPage extends StatelessWidget {
  const FirstPage(this.pdf, {super.key});

  static const _width = 44.0;

  final OpenPdf pdf;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: _width,
      height: _width / PageThumbnail.aspectRatio,
      child: PdfPageView(
        document: pdf.pdf,
        pageNumber: 1,
        decoration: _paper(context),
      ),
    ),
  );
}

BoxDecoration _paper(BuildContext context) => BoxDecoration(
  color: Colors.white,
  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
);

/// How a chosen page looks.
enum PageMark { keep, remove }

/// All pages, to choose from with a tap. A sliver.
class PagePicker extends StatelessWidget {
  const PagePicker({
    required this.pdf,
    required this.chosen,
    required this.onTap,
    this.mark = PageMark.keep,
    this.turns = 0,
    super.key,
  });

  final OpenPdf pdf;
  final Set<int> chosen;
  final ValueChanged<int> onTap;
  final PageMark mark;

  /// Shows chosen pages turned by this many quarters to the right.
  final int turns;

  @override
  Widget build(BuildContext context) {
    final label = MediaQuery.textScalerOf(context).scale(13) * 1.35;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        const gap = Space.m;
        final width = constraints.crossAxisExtent;
        final columns = max(2, (width / 124).ceil());
        final cell = (width - gap * (columns - 1)) / columns;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            mainAxisExtent: cell * 1.36 + Space.s + label,
          ),
          itemCount: pdf.pageCount,
          itemBuilder: (context, index) => _PageCell(
            pdf: pdf,
            number: index + 1,
            chosen: chosen.contains(index + 1),
            mark: mark,
            turns: turns,
            onTap: () => onTap(index + 1),
          ),
        );
      },
    );
  }
}

class _PageCell extends StatelessWidget {
  const _PageCell({
    required this.pdf,
    required this.number,
    required this.chosen,
    required this.mark,
    required this.turns,
    required this.onTap,
  });

  final OpenPdf pdf;
  final int number;
  final bool chosen;
  final PageMark mark;
  final int turns;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final removed = chosen && mark == PageMark.remove;
    final color = removed ? scheme.error : scheme.primary;
    return Semantics(
      button: true,
      selected: chosen,
      label: removed ? l10n.removeMarked(number) : l10n.readerPageShort(number),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Space.s),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(Space.s),
                    child: Opacity(
                      opacity: removed ? 0.35 : 1,
                      child: RotatedBox(
                        quarterTurns: chosen ? turns : 0,
                        child: PdfPageView(
                          document: pdf.pdf,
                          pageNumber: number,
                          decoration: _paper(context),
                        ),
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Space.s),
                      border: Border.all(
                        color: chosen ? color : scheme.outlineVariant,
                        width: chosen ? 2 : 1,
                      ),
                    ),
                  ),
                  if (chosen)
                    Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: Container(
                        margin: const EdgeInsets.all(Space.xs),
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          removed ? Icons.close_rounded : Icons.check_rounded,
                          size: 18,
                          color: removed ? scheme.onError : scheme.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.s),
            Text(
              '$number',
              maxLines: 1,
              style: theme.textTheme.labelMedium!.copyWith(
                color: chosen ? scheme.onSurface : null,
                decoration: removed ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
