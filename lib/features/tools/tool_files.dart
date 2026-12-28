import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/documents/document_actions.dart';
import '../../core/documents/password_form.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/document_tiles.dart';
import '../../data/documents/document_failure.dart';
import '../../data/documents/document_repository.dart';
import '../../data/documents/document_summary.dart';
import '../../data/pdf/pdf_engine.dart';
import '../../l10n/app_localizations.dart';
import 'page_picker.dart';

/// A PDF that a tool works on.
class ToolFile {
  const ToolFile(this.id, this.name, this.pdf, this._documents);

  final int id;
  final String name;
  final OpenPdf pdf;
  final DocumentRepository _documents;

  /// A file that was only used here does not appear in the lists.
  Future<void> close() async {
    await pdf.close();
    await _documents.discardIfUnlisted(id);
  }
}

/// Lets the user choose files and opens them, asking for passwords. Files that
/// cannot be used are explained and left out.
Future<List<ToolFile>> chooseToolFiles(
  BuildContext context,
  WidgetRef ref, {
  bool many = false,
}) async {
  final access = ref.read(documentAccessProvider);
  final documents = ref.read(documentRepositoryProvider);
  final engine = ref.read(pdfEngineProvider);
  final (recent, made) = await (
    documents.watch().first,
    documents.watchOutputs().first,
  ).wait;
  if (!context.mounted) return const [];
  final listed = {
    for (final document in recent)
      if (document.isAvailable) document.id: document,
    for (final output in made) output.document.id: output.document,
  }.values.toList()..sort((a, b) => b.lastOpened.compareTo(a.lastOpened));

  // Without anything to pick from, the system's own screen comes at once.
  final choice = listed.isEmpty
      ? const _Browse()
      : await showModalBottomSheet<_Choice>(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (context) => _ChooseSheet(documents: listed, many: many),
        );
  if (choice == null || !context.mounted) return const [];

  final files = <ToolFile>[];
  Future<void> open(Future<int> Function() find) async {
    if (!context.mounted) return;
    final file = await _open(context, documents, engine, find);
    if (file != null) files.add(file);
  }

  await guardDocument(context, () async {
    switch (choice) {
      case _Listed(:final ids):
        for (final id in ids) {
          await open(() async => id);
        }
      case _Browse():
        final uris = many ? await access.pickMany() : [?await access.pick()];
        for (final uri in uris) {
          await open(() => documents.resolve(uri));
        }
    }
  });
  if (context.mounted) return files;
  for (final file in files) {
    await file.close();
  }
  return const [];
}

Future<ToolFile?> _open(
  BuildContext context,
  DocumentRepository documents,
  PdfEngine engine,
  Future<int> Function() find,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  int? id;
  var asked = false;
  try {
    id = await find();
    final name = (await documents.record(id)).displayName;
    final pdf = await engine.open(
      await documents.open(id),
      askPassword: () async {
        if (!context.mounted) return null;
        final wasWrong = asked;
        asked = true;
        return _askPassword(context, name, wasWrong: wasWrong);
      },
    );
    final file = ToolFile(id, name, pdf, documents);
    if (pdf.allowsNewFiles) return file;
    await file.close();
    messenger.showSnackBar(SnackBar(content: Text(l10n.toolNotAllowed)));
  } on PasswordCancelled {
    await documents.discardIfUnlisted(id!);
  } catch (error) {
    if (id != null) await documents.discardIfUnlisted(id);
    final problem = error is DocumentFailure
        ? error.problem
        : DocumentProblem.unknown;
    messenger.showSnackBar(SnackBar(content: Text(problemText(problem, l10n))));
  }
  return null;
}

Future<String?> _askPassword(
  BuildContext context,
  String name, {
  required bool wasWrong,
}) => showDialog<String>(
  context: context,
  builder: (context) => Dialog.fullscreen(
    child: Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text(name, overflow: TextOverflow.ellipsis),
      ),
      body: PasswordForm(
        wasWrong: wasWrong,
        onSubmit: (password) => Navigator.pop(context, password),
      ),
    ),
  ),
);

sealed class _Choice {
  const _Choice();
}

class _Browse extends _Choice {
  const _Browse();
}

class _Listed extends _Choice {
  const _Listed(this.ids);

  final List<int> ids;
}

/// Documents the app knows, and the way to all others.
class _ChooseSheet extends StatefulWidget {
  const _ChooseSheet({required this.documents, required this.many});

  final List<DocumentSummary> documents;
  final bool many;

  @override
  State<_ChooseSheet> createState() => _ChooseSheetState();
}

class _ChooseSheetState extends State<_ChooseSheet> {
  /// In the order they were tapped.
  final _chosen = <int>[];

  void _tap(DocumentSummary document) {
    if (!widget.many) return Navigator.pop(context, _Listed([document.id]));
    setState(() {
      if (!_chosen.remove(document.id)) _chosen.add(document.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.l),
                    sliver: SliverList.list(
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            widget.many ? l10n.choosePdfs : l10n.choosePdf,
                            style: text.titleMedium,
                          ),
                        ),
                        const SizedBox(height: Space.m),
                        OutlinedButton.icon(
                          onPressed: () =>
                              Navigator.pop(context, const _Browse()),
                          icon: const Icon(Icons.folder_open_rounded),
                          label: Text(l10n.chooseBrowse),
                        ),
                        const SizedBox(height: Space.l),
                        Text(l10n.chooseFromList, style: text.labelMedium),
                        const SizedBox(height: Space.xs),
                      ],
                    ),
                  ),
                  SliverList.builder(
                    itemCount: widget.documents.length,
                    itemBuilder: (context, index) {
                      final document = widget.documents[index];
                      final chosen = _chosen.contains(document.id);
                      return MergeSemantics(
                        child: ListTile(
                          onTap: () => _tap(document),
                          leading: DocumentThumbnail(document, width: 36),
                          title: Text(
                            document.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(documentDetails(document, now, l10n)),
                          trailing: widget.many
                              ? ExcludeFocus(
                                  child: Checkbox(
                                    value: chosen,
                                    onChanged: (_) => _tap(document),
                                  ),
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            if (_chosen.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(Space.l),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, _Listed(_chosen)),
                    child: Text(l10n.chooseAdd(_chosen.length)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The file at the top of a tool screen.
class ToolFileCard extends StatelessWidget {
  const ToolFileCard({required this.file, required this.onChange, super.key});

  final ToolFile file;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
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
                      style: text.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(toolFileDetails(file, l10n), style: text.bodySmall),
                  ],
                ),
              ),
              IconButton(
                onPressed: onChange,
                tooltip: l10n.toolChange,
                icon: const Icon(Icons.swap_horiz_rounded),
              ),
            ],
          ),
        ),
        if (file.pdf.locked)
          Padding(
            padding: const EdgeInsets.only(top: Space.s),
            child: Text(l10n.toolUnlockedNote, style: text.bodySmall),
          ),
      ],
    );
  }
}
