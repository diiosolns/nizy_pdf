import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/documents/document_actions.dart';
import '../../core/widgets/document_tiles.dart';
import '../../core/widgets/message_view.dart';
import '../../data/documents/document_repository.dart';
import '../../data/documents/document_sort.dart';
import '../../data/settings/settings_repository.dart';
import '../../l10n/app_localizations.dart';

/// Finds recent, imported and favourite documents by name.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final found = ref
        .watch(documentSortProvider)
        .apply(
          searchDocuments(
            ref.watch(documentsProvider).value ?? const [],
            _text.text,
          ),
        );
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _text,
          autofocus: true,
          textInputAction: TextInputAction.search,
          style: theme.textTheme.bodyLarge,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_text.text.isNotEmpty)
            IconButton(
              onPressed: () => setState(_text.clear),
              tooltip: l10n.clearSearch,
              icon: const Icon(Icons.close_rounded),
            ),
        ],
      ),
      body: found.isEmpty
          ? MessageView(
              title: l10n.searchEmptyTitle,
              body: l10n.searchEmptyBody,
            )
          : SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: maxContentWidth),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(Space.l),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: found.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => DocumentRow(
                      document: found[index],
                      now: now,
                      onOpen: (document) => openDocument(context, document),
                      onMore: (document) =>
                          showDocumentMenu(context, ref, document),
                      onFind: (document) =>
                          findDocument(context, ref, document.id),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
