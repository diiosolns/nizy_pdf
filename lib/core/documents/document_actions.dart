import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme/app_theme.dart';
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

/// Lets the user choose the new place of a missing file. Returns true when the
/// document can be opened again.
Future<bool> findDocument(BuildContext context, WidgetRef ref, int id) async {
  var found = false;
  final documents = ref.read(documentRepositoryProvider);
  await guardDocument(context, () async {
    final uri = await ref.read(documentAccessProvider).pick();
    if (uri == null) return;
    await documents.relink(id, uri);
    found = true;
  });
  return found;
}

enum _Action { find, share, rename, information, remove }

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
          if (available) item(_Action.share, Icons.share_outlined, l10n.share),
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
        ],
      );
    },
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _Action.find:
      await findDocument(context, ref, document.id);
    case _Action.share:
      await guardDocument(context, () => documents.share(document.id));
    case _Action.rename:
      final name = await showRenameDialog(context, document.name);
      if (name == null || !context.mounted) return;
      await guardDocument(context, () => documents.rename(document.id, name));
    case _Action.information:
      await showInformation(context, document);
    case _Action.remove:
      await _remove(context, documents, document);
  }
}

Future<void> _remove(
  BuildContext context,
  DocumentRepository documents,
  DocumentSummary document,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  // The app's copy may be the only one left, so this needs a second thought.
  if (document.isPrivateCopy && !document.isFavourite) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.removeCopyTitle),
        content: Text(l10n.removeCopyBody),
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
    if (confirmed != true) return;
  }
  await documents.removeFromHistory(document.id);
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        document.isPrivateCopy ? l10n.removed : l10n.removedFileKept,
      ),
    ),
  );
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
    l10n.infoStored: document.isPrivateCopy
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
