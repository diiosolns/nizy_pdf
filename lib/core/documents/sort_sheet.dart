import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../data/documents/document_sort.dart';
import '../../data/settings/settings_repository.dart';
import '../../l10n/app_localizations.dart';

/// Changes the order at once, behind the sheet.
Future<void> showSortSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => const _SortSheet(),
);

class _SortSheet extends ConsumerWidget {
  const _SortSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sort = ref.watch(documentSortProvider);
    final controller = ref.read(documentSortProvider.notifier);
    final (up, down) = switch (sort.field) {
      SortField.name => (l10n.sortNameUp, l10n.sortNameDown),
      SortField.size => (l10n.sortSizeUp, l10n.sortSizeDown),
      SortField.lastOpened ||
      SortField.modified => (l10n.sortDateUp, l10n.sortDateDown),
    };
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                0,
                Space.xl,
                Space.s,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.sort,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            RadioGroup<SortField>(
              groupValue: sort.field,
              onChanged: (field) => controller.set(
                DocumentSort(
                  field!,
                  // The direction most people want first.
                  ascending: field == SortField.name,
                ),
              ),
              child: Column(
                children: [
                  for (final (field, label) in [
                    (SortField.lastOpened, l10n.sortLastOpened),
                    (SortField.name, l10n.sortName),
                    (SortField.size, l10n.sortSize),
                    (SortField.modified, l10n.sortModified),
                  ])
                    RadioListTile<SortField>(value: field, title: Text(label)),
                ],
              ),
            ),
            const Divider(),
            RadioGroup<bool>(
              groupValue: sort.ascending,
              onChanged: (ascending) => controller.set(
                DocumentSort(sort.field, ascending: ascending!),
              ),
              child: Column(
                children: [
                  for (final (ascending, label) in [(true, up), (false, down)])
                    RadioListTile<bool>(value: ascending, title: Text(label)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
