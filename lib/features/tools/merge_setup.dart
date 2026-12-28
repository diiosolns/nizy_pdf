import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../data/tools/tool_runner.dart';
import '../../l10n/app_localizations.dart';
import 'page_picker.dart';
import 'tool_files.dart';
import 'tool_frame.dart';
import 'tool_jobs.dart';

class MergeSetup extends StatelessWidget {
  const MergeSetup({
    required this.files,
    required this.onAdd,
    required this.onRemove,
    required this.onMove,
    required this.onRun,
    super.key,
  });

  final List<ToolFile> files;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final ReorderCallback onMove;
  final ValueChanged<ToolJob> onRun;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final pages = files.fold(0, (sum, file) => sum + file.pdf.pageCount);
    final enough = files.length > 1;
    return ToolFrame(
      action: l10n.mergeRun(files.length),
      note: [
        enough ? l10n.mergeSummary(files.length, pages) : l10n.mergeNeedTwo,
        if (files.any((file) => file.pdf.locked)) l10n.toolUnlockedNote,
      ].join(' '),
      onAction: enough
          ? () => onRun(
              ToolJobs(
                l10n,
              ).merge([for (final file in files) file.pdf], files.first.name),
            )
          : null,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: Space.l),
            child: Text(l10n.mergeHint, style: text.bodyLarge),
          ),
        ),
        SliverReorderableList(
          itemCount: files.length,
          onReorderItem: onMove,
          itemBuilder: (context, index) {
            final file = files[index];
            return Padding(
              key: ObjectKey(file),
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(
                  Space.m,
                  Space.s,
                  0,
                  Space.s,
                ),
                child: Row(
                  children: [
                    FirstPage(file.pdf),
                    const SizedBox(width: Space.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleSmall!.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            toolFileDetails(file, l10n),
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => onRemove(index),
                      tooltip: l10n.removeItem(file.name),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    DragHandle(index: index, label: l10n.mergeMove(file.name)),
                  ],
                ),
              ),
            );
          },
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.mergeAdd),
            ),
          ),
        ),
      ],
    );
  }
}

/// Starts dragging at once. A screen reader moves the row with its actions.
class DragHandle extends StatelessWidget {
  const DragHandle({required this.index, required this.label, super.key});

  final int index;
  final String label;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      label: label,
      child: SizedBox.square(
        dimension: 48,
        child: Icon(
          Icons.drag_handle_rounded,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}
