import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/widgets/page_frame.dart';
import '../../l10n/app_localizations.dart';
import 'tool_card.dart';

enum PdfTool { merge, split, extract, images, rotate, remove, compress }

class ToolsView extends StatelessWidget {
  const ToolsView({this.onSelect, super.key});

  final void Function(PdfTool tool)? onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = [for (final tool in PdfTool.values) _card(tool, l10n)];
    // Larger text gets fewer, wider columns.
    final minWidth = MediaQuery.textScalerOf(context).scale(150);
    return PageFrame(
      title: l10n.tabTools,
      slivers: [
        SliverLayoutBuilder(
          builder: (context, constraints) {
            final columns = (constraints.crossAxisExtent / minWidth)
                .floor()
                .clamp(1, 3);
            return SliverList.separated(
              itemCount: (cards.length / columns).ceil(),
              separatorBuilder: (_, _) => const SizedBox(height: Space.m),
              itemBuilder: (context, row) => IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: Space.m),
                      Expanded(
                        child:
                            cards.elementAtOrNull(row * columns + column) ??
                            const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _card(PdfTool tool, AppLocalizations l10n) {
    final (icon, title, hint) = switch (tool) {
      PdfTool.merge => (
        Icons.call_merge_rounded,
        l10n.toolMerge,
        l10n.toolMergeHint,
      ),
      PdfTool.split => (
        Icons.horizontal_split_outlined,
        l10n.toolSplit,
        l10n.toolSplitHint,
      ),
      PdfTool.extract => (
        Icons.file_download_outlined,
        l10n.toolExtract,
        l10n.toolExtractHint,
      ),
      PdfTool.images => (
        Icons.image_outlined,
        l10n.toolImages,
        l10n.toolImagesHint,
      ),
      PdfTool.rotate => (
        Icons.rotate_right_rounded,
        l10n.toolRotate,
        l10n.toolRotateHint,
      ),
      PdfTool.remove => (
        Icons.delete_outline_rounded,
        l10n.toolRemove,
        l10n.toolRemoveHint,
      ),
      PdfTool.compress => (
        Icons.compress_rounded,
        l10n.toolCompress,
        l10n.toolCompressHint,
      ),
    };
    return ToolCard(
      icon: icon,
      title: title,
      hint: hint,
      onTap: onSelect == null ? null : () => onSelect!(tool),
    );
  }
}
