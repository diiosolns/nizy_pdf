import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme/app_theme.dart';
import '../../data/documents/bookmark_repository.dart';
import '../../data/documents/document_failure.dart';
import '../../data/documents/document_repository.dart';
import '../../data/documents/document_summary.dart';
import '../../l10n/app_localizations.dart';
import '../format/document_format.dart';
import 'rename_dialog.dart';

String problemText(DocumentProblem problem, AppLocalizations l10n) =>
    switch (problem) {
      DocumentProblem.notFound => l10n.problemNotFound,
      DocumentProblem.accessLost => l10n.problemAccessLost,
      DocumentProblem.corrupt => l10n.problemCorrupt,
      DocumentProblem.unsupported => l10n.problemUnsupported,
      DocumentProblem.lowStorage => l10n.problemLowStorage,
      DocumentProblem.cannotPrint => l10n.problemCannotPrint,
      DocumentProblem.unknown => l10n.problemUnknown,
    };

void openDocument(BuildContext context, DocumentSummary document) =>
    context.push(Routes.document(document.id));

/// Lets the user choose a file and shows it.
Future<void> pickAndOpen(BuildContext context, WidgetRef ref) =>
    guardDocument(context, () async {
      final uri = await ref.read(documentAccessProvider).pick();
      if (uri != null && context.mounted) {
        unawaited(context.push(Routes.file(uri)));
      }
    });

/// Lets the user choose the new place of a missing file. Returns the entry to
/// open, which is another one when the file was already listed.
Future<int?> findDocument(BuildContext context, WidgetRef ref, int id) async {
  int? found;
  final documents = ref.read(documentRepositoryProvider);
  await guardDocument(context, () async {
    final uri = await ref.read(documentAccessProvider).pick();
    if (uri == null) return;
    found = await documents.relink(id, uri);
  });
  return found;
}

enum _Action {
  find,
  favourite,
  share,
  save,
  rename,
  information,
  remove,
  delete,
}

/// Everything a document offers besides opening it.
Future<void> showDocumentMenu(
  BuildContext context,
  WidgetRef ref,
  DocumentSummary document,
) async {
  final documents = ref.read(documentRepositoryProvider);
  final l10n = AppLocalizations.of(context);
  final available = document.isAvailable;
  // A cloud provider may be slow to answer. The menu does not wait for it.
  final canRename =
      available &&
      await documents
          .canRename(document.id)
          .timeout(const Duration(milliseconds: 300), onTimeout: () => false);
  if (!context.mounted) return;
  final action = await showModalBottomSheet<_Action>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      Widget item(_Action action, IconData icon, String label) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.xl),
        onTap: () => Navigator.pop(context, action),
      );
      return _SheetFrame(
        title: document.name,
        children: [
          if (!available)
            item(_Action.find, Icons.search_rounded, l10n.findFile),
          item(
            _Action.favourite,
            document.isFavourite
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            document.isFavourite
                ? l10n.removeFromFavourites
                : l10n.addToFavourites,
          ),
          if (available) item(_Action.share, Icons.share_outlined, l10n.share),
          if (document.isGenerated)
            item(_Action.save, Icons.save_alt_rounded, l10n.saveToPhone),
          if (canRename)
            item(
              _Action.rename,
              Icons.drive_file_rename_outline_rounded,
              l10n.rename,
            ),
          item(
            _Action.information,
            Icons.info_outline_rounded,
            l10n.fileInformation,
          ),
          if (document.inHistory)
            item(_Action.remove, Icons.history_rounded, l10n.removeFromHistory),
          if (document.isGenerated)
            item(_Action.delete, Icons.delete_outline_rounded, l10n.deleteFile),
        ],
      );
    },
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _Action.find:
      await findDocument(context, ref, document.id);
    case _Action.favourite:
      await toggleFavourite(context, ref, document);
    case _Action.share:
      await guardDocument(context, () => documents.share(document.id));
    case _Action.save:
      await saveToPhone(context, ref, document.id);
    case _Action.rename:
      final name = await showRenameDialog(context, document.name);
      if (name == null || !context.mounted) return;
      await guardDocument(context, () => documents.rename(document.id, name));
    case _Action.information:
      await showInformation(context, document);
    case _Action.remove:
      await _remove(context, ref, document);
    case _Action.delete:
      await _deleteOutput(context, ref, document);
  }
}

/// Copies a file made by a tool to a place the user chooses.
Future<void> saveToPhone(BuildContext context, WidgetRef ref, int id) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final documents = ref.read(documentRepositoryProvider);
  await guardDocument(context, () async {
    if (await documents.saveToPhone(id)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.savedToPhone)));
    }
  });
}

Future<void> _deleteOutput(
  BuildContext context,
  WidgetRef ref,
  DocumentSummary document,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final documents = ref.read(documentRepositoryProvider);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(l10n.deleteFileTitle),
      content: Text(l10n.deleteFileBody(document.name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  await documents.deleteOutput(document.id);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.deleted)));
}

/// Adds or removes the star of [document].
Future<void> toggleFavourite(
  BuildContext context,
  WidgetRef ref,
  DocumentSummary document,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final documents = ref.read(documentRepositoryProvider);
  final add = !document.isFavourite;
  if (!add &&
      !document.inHistory &&
      !await _confirmForgetting(context, ref, document)) {
    return;
  }
  await documents.setFavourite(document.id, add);
  final message = add
      ? l10n.addedToFavourites
      : document.isPrivateCopy
      ? l10n.removedFromFavourites
      : l10n.removedFromFavouritesFileKept;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> _remove(
  BuildContext context,
  WidgetRef ref,
  DocumentSummary document,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final documents = ref.read(documentRepositoryProvider);
  if (!document.isFavourite &&
      !await _confirmForgetting(context, ref, document)) {
    return;
  }
  await documents.removeFromHistory(document.id);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          document.isPrivateCopy ? l10n.removed : l10n.removedFileKept,
        ),
      ),
    );
}

/// Taking a document off its last list deletes its entry. That needs a second
/// thought when the app's copy may be the only one left, or bookmarks would go.
Future<bool> _confirmForgetting(
  BuildContext context,
  WidgetRef ref,
  DocumentSummary document,
) async {
  // A file made by a tool stays under Tools with everything about it.
  if (document.isGenerated) return true;
  final l10n = AppLocalizations.of(context);
  final bookmarks = await ref
      .read(bookmarkRepositoryProvider)
      .count(document.id);
  if (!document.isPrivateCopy && bookmarks == 0) return true;
  if (!context.mounted) return false;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(l10n.removeCopyTitle),
      content: Text(
        [
          if (document.isPrivateCopy) l10n.removeCopyBody,
          if (bookmarks > 0) l10n.removeBookmarksBody(bookmarks),
        ].join('\n\n'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.remove),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

Future<void> showInformation(BuildContext context, DocumentSummary document) {
  final l10n = AppLocalizations.of(context);
  final date = DateFormat.yMMMd(l10n.localeName).add_jm();
  final facts = {
    if (document.sizeBytes case final size?)
      l10n.infoSize: formatFileSize(size, l10n.localeName),
    if (document.pageCount case final count?) l10n.infoPages: '$count',
    if ((document.currentPage, document.pageCount) case (
      final page?,
      final count?,
    ))
      l10n.infoProgress: l10n.pageOf(page, count),
    if (document.modified case final modified?)
      l10n.infoModified: date.format(modified),
    l10n.infoLastOpened: date.format(document.lastOpened),
    l10n.infoStored: document.isGenerated
        ? l10n.infoStoredGenerated
        : document.isPrivateCopy
        ? l10n.infoStoredCopy
        : l10n.infoStoredOriginal,
  };
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _SheetFrame(
      title: document.name,
      children: [
        for (final MapEntry(:key, :value) in facts.entries)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.xl,
                vertical: Space.s,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(key, style: Theme.of(context).textTheme.bodySmall),
                  Text(value, style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: Space.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.s),
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          ...children,
        ],
      ),
    ),
  );
}

/// Shows a failure as a short message instead of throwing it.
Future<void> guardDocument(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  try {
    await action();
  } on DocumentFailure catch (failure) {
    messenger.showSnackBar(
      SnackBar(content: Text(problemText(failure.problem, l10n))),
    );
  }
}
