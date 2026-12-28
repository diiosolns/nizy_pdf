import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../data/database/library_database.dart';
import '../../data/documents/bookmark_repository.dart';
import '../../l10n/app_localizations.dart';

enum _Action { rename, remove }

/// The marked pages of the open document.
class BookmarksTab extends ConsumerWidget {
  const BookmarksTab({
    required this.documentId,
    required this.pageCount,
    required this.onPage,
    super.key,
  });

  final int documentId;
  final int pageCount;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bookmarks = ref.watch(bookmarksProvider(documentId)).value;
    if (bookmarks == null) return const SizedBox.expand();
    if (bookmarks.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.xl),
          child: Text(l10n.bookmarksEmpty, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.only(
        top: Space.s,
        bottom: Space.l + MediaQuery.viewPaddingOf(context).bottom,
      ),
      itemCount: bookmarks.length,
      itemBuilder: (context, index) => _row(context, ref, bookmarks[index]),
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, Bookmark bookmark) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final page = l10n.readerPageShort(bookmark.page);
    final name = bookmark.label;
    // The file can be replaced by a shorter one.
    final gone = bookmark.page > pageCount;
    final details = [
      if (name != null) page,
      if (gone) l10n.bookmarkGone,
    ].join(' · ');
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(
        start: Space.xl,
        end: Space.s,
      ),
      leading: Icon(
        Icons.bookmark_rounded,
        color: gone ? scheme.onSurfaceVariant : scheme.onPrimaryContainer,
      ),
      title: Text(name ?? page, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: details.isEmpty ? null : Text(details),
      onTap: gone ? null : () => onPage(bookmark.page),
      trailing: PopupMenuButton<_Action>(
        tooltip: l10n.moreOptionsFor(name ?? page),
        onSelected: (action) => _run(context, ref, bookmark, action),
        itemBuilder: (context) => [
          PopupMenuItem(
            value: _Action.rename,
            child: Text(
              name == null ? l10n.bookmarkAddName : l10n.bookmarkChangeName,
            ),
          ),
          PopupMenuItem(value: _Action.remove, child: Text(l10n.remove)),
        ],
      ),
    );
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Bookmark bookmark,
    _Action action,
  ) async {
    final bookmarks = ref.read(bookmarkRepositoryProvider);
    switch (action) {
      case _Action.rename:
        final name = await showDialog<String>(
          context: context,
          builder: (context) => _NameDialog(bookmark.label ?? ''),
        );
        if (name != null) await bookmarks.rename(bookmark.id, name);
      case _Action.remove:
        await bookmarks.remove(bookmark.id);
    }
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog(this.current);

  final String current;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _text = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _text.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.bookmarkNameTitle),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: 80,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: l10n.bookmarkName,
          counterText: '',
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}
