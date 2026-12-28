import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/documents/document_actions.dart';
import '../../core/format/document_format.dart';
import '../../core/widgets/document_tiles.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/page_thumbnail.dart';
import '../../data/documents/document_repository.dart';
import '../../l10n/app_localizations.dart';

/// Every file the tools have made, newest first.
class OutputsScreen extends ConsumerWidget {
  const OutputsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final outputs = ref.watch(outputsProvider).value;
    final now = DateTime.now();
    final total = (outputs ?? const []).fold(
      0,
      (sum, output) => sum + (output.document.sizeBytes ?? 0),
    );
    return Scaffold(
      body: PageFrame(
        title: l10n.outputs,
        leading: const BackButton(),
        slivers: [
          if (outputs == null)
            const SliverToBoxAdapter()
          else if (outputs.isEmpty)
            EmptyState(
              illustration: const PageThumbnail(width: 96),
              title: l10n.outputsEmptyTitle,
              body: l10n.outputsEmptyBody,
            )
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: Space.l),
                child: Text(
                  l10n.outputsTotal(
                    outputs.length,
                    formatFileSize(total, l10n.localeName),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            SliverList.separated(
              itemCount: outputs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => DocumentRow(
                document: outputs[index].document,
                now: now,
                onOpen: (document) => openDocument(context, document),
                onMore: (document) => showDocumentMenu(context, ref, document),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
