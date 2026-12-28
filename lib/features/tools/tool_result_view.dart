import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/documents/document_actions.dart';
import '../../core/format/document_format.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/document_tiles.dart';
import '../../data/documents/document_repository.dart';
import '../../data/tools/pdf_tool.dart';
import '../../data/tools/tool_runner.dart';
import '../../l10n/app_localizations.dart';
import 'tool_frame.dart';

/// What was saved, and what to do with it.
class ToolResultView extends ConsumerWidget {
  const ToolResultView({required this.tool, required this.result, super.key});

  final PdfTool tool;
  final ToolResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // Follows a new name or a deleted file.
    final outputs = {
      for (final output
          in ref.watch(outputsProvider).value ?? const <OutputSummary>[])
        output.document.id: output.document,
    };
    final documents = [for (final id in result.documents) ?outputs[id]];
    final single = result.documents.length == 1 ? documents.firstOrNull : null;
    final now = DateTime.now();
    return Column(
      children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: ListView(
                padding: const EdgeInsets.all(Space.xl),
                children: [
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _DoneMark(),
                  ),
                  const SizedBox(height: Space.xl),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      tool == PdfTool.compress
                          ? l10n.resultSmaller
                          : result.documents.length == 1
                          ? l10n.resultSaved
                          : l10n.resultSavedMany(result.documents.length),
                      style: text.titleLarge,
                    ),
                  ),
                  const SizedBox(height: Space.l),
                  for (final document in documents)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: DocumentRow(
                        document: document,
                        now: now,
                        onOpen: (document) => openDocument(context, document),
                        onMore: (document) =>
                            showDocumentMenu(context, ref, document),
                      ),
                    ),
                  if (tool == PdfTool.compress) _Sizes(result),
                  const SizedBox(height: Space.s),
                  Text(
                    [
                      if (tool != PdfTool.images) l10n.resultOriginal,
                      result.documents.length == 1
                          ? l10n.resultWhere
                          : l10n.resultWhereMany,
                    ].join(' '),
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (single != null)
          ToolBottomBar(
            children: [
              FilledButton(
                onPressed: () => openDocument(context, single),
                child: Text(l10n.open),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => guardDocument(
                        context,
                        () => ref
                            .read(documentRepositoryProvider)
                            .share(single.id),
                      ),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.share),
                    ),
                  ),
                  const SizedBox(width: Space.s),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => saveToPhone(context, ref, single.id),
                      icon: const Icon(Icons.save_alt_rounded),
                      label: Text(l10n.saveToPhone),
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class _DoneMark extends StatelessWidget {
  const _DoneMark();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: dark ? Palette.greenDeep : Palette.greenLight,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.check_rounded,
        size: 32,
        color: dark ? Palette.greenLight : Palette.greenDeep,
      ),
    );
  }
}

class _Sizes extends StatelessWidget {
  const _Sizes(this.result);

  final ToolResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    Widget size(String label, int bytes) => MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall),
          Text(formatFileSize(bytes, l10n.localeName), style: text.titleLarge),
        ],
      ),
    );
    return AppCard(
      padding: const EdgeInsets.all(Space.l),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Space.xl,
        runSpacing: Space.s,
        children: [
          size(l10n.resultBefore, result.sizeBefore),
          Icon(
            Icons.chevron_right_rounded,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          size(l10n.resultAfter, result.sizeAfter),
        ],
      ),
    );
  }
}
