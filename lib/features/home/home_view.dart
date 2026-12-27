import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/widgets/document_tiles.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/nizy_logo.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/page_thumbnail.dart';
import '../../data/documents/document_summary.dart';
import '../../l10n/app_localizations.dart';

/// The Home layout. It holds no state and does no work of its own.
///
/// An action without a callback is hidden, except Open PDF, which is disabled.
class HomeView extends StatelessWidget {
  const HomeView({
    required this.now,
    required this.recent,
    this.continueReading,
    this.showGrid = false,
    this.onOpenPdf,
    this.onOpen,
    this.onMore,
    this.onFind,
    this.onSearch,
    this.onSort,
    this.onToggleGrid,
    super.key,
  });

  final DateTime now;
  final List<DocumentSummary> recent;
  final DocumentSummary? continueReading;
  final bool showGrid;
  final VoidCallback? onOpenPdf;
  final DocumentCallback? onOpen;
  final DocumentCallback? onMore;
  final DocumentCallback? onFind;
  final VoidCallback? onSearch;
  final VoidCallback? onSort;
  final VoidCallback? onToggleGrid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final openButton = FilledButton.icon(
      onPressed: onOpenPdf,
      icon: const Icon(Icons.folder_open_rounded),
      label: Text(l10n.openPdf),
    );
    final isEmpty = recent.isEmpty && continueReading == null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= wideLayoutWidth;
        return PageFrame(
          title: l10n.appName,
          leading: const NizyLogo(),
          maxWidth: wide && !isEmpty ? 1200 : maxContentWidth,
          actions: [
            if (!isEmpty && onSearch != null)
              IconButton(
                onPressed: onSearch,
                tooltip: l10n.search,
                icon: const Icon(Icons.search_rounded),
              ),
          ],
          slivers: [
            if (isEmpty)
              EmptyState(
                illustration: const PageThumbnail(width: 120),
                title: l10n.homeEmptyTitle,
                body: l10n.homeEmptyBody,
                action: openButton,
                note: l10n.homeEmptyPrivacy,
              )
            else if (wide)
              SliverCrossAxisGroup(
                slivers: [
                  SliverConstrainedCrossAxis(
                    maxExtent: 320,
                    sliver: SliverToBoxAdapter(child: _lead(openButton)),
                  ),
                  const SliverConstrainedCrossAxis(
                    maxExtent: Space.xl,
                    sliver: SliverToBoxAdapter(),
                  ),
                  SliverCrossAxisExpanded(flex: 1, sliver: _recent(context)),
                ],
              )
            else ...[
              SliverToBoxAdapter(child: _lead(openButton)),
              const SliverToBoxAdapter(child: SizedBox(height: Space.l)),
              _recent(context),
            ],
          ],
        );
      },
    );
  }

  Widget _lead(Widget openButton) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      openButton,
      if (continueReading != null) ...[
        const SizedBox(height: Space.l),
        ContinueReadingCard(document: continueReading!, onOpen: onOpen),
      ],
    ],
  );

  Widget _recent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    if (recent.isEmpty) return const SliverToBoxAdapter();
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.recent,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                if (onSort != null)
                  IconButton(
                    onPressed: onSort,
                    tooltip: l10n.sort,
                    color: color,
                    icon: const Icon(Icons.swap_vert_rounded),
                  ),
                if (onToggleGrid != null)
                  IconButton(
                    onPressed: onToggleGrid,
                    tooltip: showGrid ? l10n.showAsList : l10n.showAsGrid,
                    color: color,
                    icon: Icon(
                      showGrid
                          ? Icons.format_list_bulleted_rounded
                          : Icons.grid_view_rounded,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: Space.s)),
        if (showGrid)
          SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: Space.m,
              crossAxisSpacing: Space.m,
              mainAxisExtent: DocumentGridTile.heightFor(context),
            ),
            itemCount: recent.length,
            itemBuilder: (context, index) => DocumentGridTile(
              document: recent[index],
              now: now,
              onOpen: onOpen,
              onMore: onMore,
            ),
          )
        else
          SliverList.separated(
            itemCount: recent.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => DocumentRow(
              document: recent[index],
              now: now,
              onOpen: onOpen,
              onMore: onMore,
              onFind: onFind,
            ),
          ),
      ],
    );
  }
}
