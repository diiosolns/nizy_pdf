import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../data/documents/document_summary.dart';
import '../../l10n/app_localizations.dart';
import '../format/document_format.dart';
import 'app_card.dart';
import 'page_thumbnail.dart';

typedef DocumentCallback = void Function(DocumentSummary document);

/// Size and pages when known, and the last opened date. A document that was
/// started shows its progress in place of the page count.
String documentDetails(
  DocumentSummary document,
  DateTime now,
  AppLocalizations l10n, {
  bool withPages = true,
}) => [
  if (document.sizeBytes case final size?)
    formatFileSize(size, l10n.localeName),
  if (withPages && document.isUnfinished)
    l10n.pageOf(document.currentPage!, document.pageCount!)
  else if (withPages && document.pageCount != null)
    l10n.pageCount(document.pageCount!),
  formatOpenedDate(document.lastOpened, now, l10n),
].join(' · ');

/// A missing file cannot open, so a tap offers what can still be done.
VoidCallback? _tapAction(
  DocumentSummary document, {
  required DocumentCallback? onOpen,
  required DocumentCallback? onMore,
}) {
  final action = document.isAvailable ? onOpen : onMore;
  return action == null ? null : () => action(document);
}

/// One document in a list.
class DocumentRow extends StatelessWidget {
  const DocumentRow({
    required this.document,
    required this.now,
    this.onOpen,
    this.onMore,
    this.onFind,
    super.key,
  });

  final DocumentSummary document;
  final DateTime now;
  final DocumentCallback? onOpen;
  final DocumentCallback? onMore;

  /// Offered in place of the menu when the file is missing.
  final DocumentCallback? onFind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final missing = !document.isAvailable;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(Space.m, Space.s, 0, Space.s),
      onTap: _tapAction(document, onOpen: onOpen, onMore: onMore),
      child: Row(
        children: [
          if (missing)
            const _MissingThumbnail()
          else
            DocumentThumbnail(document, width: 44),
          const SizedBox(width: Space.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  missing
                      ? l10n.fileMissing
                      : documentDetails(document, now, l10n),
                  style: missing
                      ? theme.textTheme.bodySmall!.copyWith(
                          color: theme.colorScheme.error,
                        )
                      : theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (missing)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.s),
              child: FilledButton(
                onPressed: onFind == null ? null : () => onFind!(document),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: Space.m),
                ),
                child: Text(l10n.findFile),
              ),
            )
          else ...[
            if (document.isFavourite)
              Padding(
                padding: const EdgeInsets.only(left: Space.s),
                child: Icon(
                  Icons.star_rounded,
                  color: theme.colorScheme.onPrimaryContainer,
                  semanticLabel: l10n.favourite,
                ),
              ),
            _MoreButton(document: document, onMore: onMore),
          ],
        ],
      ),
    );
  }
}

/// One document in the grid.
class DocumentGridTile extends StatelessWidget {
  const DocumentGridTile({
    required this.document,
    required this.now,
    this.onOpen,
    this.onMore,
    super.key,
  });

  /// Tall enough for the preview and two lines of text at the user's text size.
  static double heightFor(BuildContext context) =>
      136 + MediaQuery.textScalerOf(context).scale(48);

  final DocumentSummary document;
  final DateTime now;
  final DocumentCallback? onOpen;
  final DocumentCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final missing = !document.isAvailable;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(Space.m, Space.m, 0, Space.s),
      onTap: _tapAction(document, onOpen: onOpen, onMore: onMore),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(right: Space.m),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: missing
                  ? const _MissingThumbnail()
                  : DocumentThumbnail(document, width: 64),
            ),
          ),
          if (document.isUnfinished)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, Space.s, Space.m, Space.xs),
              child: Semantics(
                label: l10n.pageOf(document.currentPage!, document.pageCount!),
                child: _ProgressBar(document),
              ),
            )
          else
            const SizedBox(height: Space.s),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      missing
                          ? l10n.fileMissing
                          : documentDetails(
                              document,
                              now,
                              l10n,
                              withPages: false,
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: missing
                          ? theme.textTheme.bodySmall!.copyWith(
                              color: theme.colorScheme.error,
                            )
                          : theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (document.isFavourite)
                Icon(
                  Icons.star_rounded,
                  size: 20,
                  color: theme.colorScheme.onPrimaryContainer,
                  semanticLabel: l10n.favourite,
                ),
              _MoreButton(document: document, onMore: onMore),
            ],
          ),
        ],
      ),
    );
  }
}

/// The unfinished document at the top of Home.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({required this.document, this.onOpen, super.key});

  final DocumentSummary document;
  final DocumentCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final page = document.currentPage ?? 1;
    final total = document.pageCount;
    return MergeSemantics(
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: onOpen == null ? null : () => onOpen!(document),
        child: Row(
          children: [
            DocumentThumbnail(document, width: 72),
            const SizedBox(width: Space.l),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.continueReading, style: theme.textTheme.bodySmall),
                  const SizedBox(height: Space.xs),
                  Text(
                    document.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  if (total != null && total > 0) ...[
                    const SizedBox(height: Space.m),
                    // The text below says the same, so it is not read twice.
                    _ProgressBar(document),
                    const SizedBox(height: Space.s),
                    Text(
                      l10n.pageOf(page, total),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How far a document was read. Silent for a screen reader, so the caller says
/// it in words.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar(this.document);

  final DocumentSummary document;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: ((document.currentPage ?? 1) / document.pageCount!).clamp(0, 1),
        minHeight: 4,
        borderRadius: BorderRadius.circular(2),
        color: scheme.onPrimaryContainer,
        backgroundColor: scheme.outlineVariant,
      ),
    );
  }
}

/// The cached first page of a listed document.
class DocumentThumbnail extends StatelessWidget {
  const DocumentThumbnail(this.document, {required this.width, super.key});

  final DocumentSummary document;
  final double width;

  @override
  Widget build(BuildContext context) => PageThumbnail(
    width: width,
    lockedLabel: document.isLocked ? AppLocalizations.of(context).locked : null,
    image: switch (document.thumbnailPath) {
      final path? => FileImage(File(path)),
      null => null,
    },
  );
}

class _MoreButton extends StatelessWidget {
  const _MoreButton({required this.document, required this.onMore});

  final DocumentSummary document;
  final DocumentCallback? onMore;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onMore == null ? null : () => onMore!(document),
    tooltip: AppLocalizations.of(context).moreOptionsFor(document.name),
    color: Theme.of(context).colorScheme.onSurfaceVariant,
    icon: const Icon(Icons.more_vert_rounded),
  );
}

class _MissingThumbnail extends StatelessWidget {
  const _MissingThumbnail();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44 / PageThumbnail.aspectRatio,
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(
        Icons.info_outline_rounded,
        size: 20,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
