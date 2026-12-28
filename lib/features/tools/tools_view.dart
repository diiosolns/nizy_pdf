import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/settings_group.dart';
import '../../data/tools/pdf_tool.dart';
import '../../l10n/app_localizations.dart';
import 'tool_card.dart';
import 'tool_texts.dart';

class ToolsView extends StatelessWidget {
  const ToolsView({
    this.onSelect,
    this.outputCount = 0,
    this.onOutputs,
    this.banner,
    super.key,
  });

  final void Function(PdfTool tool)? onSelect;

  /// Files the tools have made.
  final int outputCount;
  final VoidCallback? onOutputs;
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = [for (final tool in PdfTool.values) _card(tool, l10n)];
    // Larger text gets fewer, wider columns.
    final minWidth = MediaQuery.textScalerOf(context).scale(150);
    return PageFrame(
      title: l10n.tabTools,
      banner: banner,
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
        if (outputCount > 0)
          SliverPadding(
            padding: const EdgeInsets.only(top: Space.xl),
            sliver: SliverToBoxAdapter(
              child: AppCard(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: SettingsRow(
                  title: l10n.outputs,
                  value: l10n.outputsCount(outputCount),
                  onTap: onOutputs,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _card(PdfTool tool, AppLocalizations l10n) {
    final (:icon, :title, :hint, start: _) = describeTool(tool, l10n);
    return ToolCard(
      icon: icon,
      title: title,
      hint: hint,
      onTap: onSelect == null ? null : () => onSelect!(tool),
    );
  }
}
