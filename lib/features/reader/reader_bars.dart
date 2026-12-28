import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Moves a bar in and out over the page. The page itself does not move.
class SlidingBar extends StatelessWidget {
  const SlidingBar({
    required this.shown,
    required this.hiddenOffset,
    required this.duration,
    required this.child,
    super.key,
  });

  final bool shown;

  /// In sizes of the bar.
  final Offset hiddenOffset;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: IgnorePointer(
      ignoring: !shown,
      child: ExcludeFocus(
        excluding: !shown,
        child: ExcludeSemantics(
          excluding: !shown,
          child: AnimatedSlide(
            offset: shown ? Offset.zero : hiddenOffset,
            duration: duration,
            curve: Curves.easeOut,
            child: child,
          ),
        ),
      ),
    ),
  );
}

enum ReaderMenuItem { favourite, print, information }

class ReaderTopBar extends StatelessWidget {
  const ReaderTopBar({
    required this.name,
    required this.page,
    required this.pageCount,
    required this.isFavourite,
    required this.onLeave,
    required this.onShare,
    required this.onMenu,
    super.key,
  });

  static const height = kToolbarHeight;

  final String name;
  final int page;
  final int pageCount;
  final bool isFavourite;
  final VoidCallback onLeave;
  final VoidCallback onShare;
  final ValueChanged<ReaderMenuItem> onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      child: AppBar(
        primary: false,
        backgroundColor: theme.colorScheme.surfaceContainer,
        shape: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        leading: BackButton(onPressed: onLeave),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall,
            ),
            Text(
              l10n.pageOf(page, pageCount),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: onShare,
            tooltip: l10n.share,
            icon: const Icon(Icons.share_outlined),
          ),
          PopupMenuButton<ReaderMenuItem>(
            tooltip: l10n.readerMore,
            onSelected: onMenu,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: ReaderMenuItem.favourite,
                child: Text(
                  isFavourite
                      ? l10n.removeFromFavourites
                      : l10n.addToFavourites,
                ),
              ),
              PopupMenuItem(
                value: ReaderMenuItem.print,
                child: Text(l10n.print),
              ),
              PopupMenuItem(
                value: ReaderMenuItem.information,
                child: Text(l10n.fileInformation),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReaderBottomBar extends StatefulWidget {
  const ReaderBottomBar({
    required this.page,
    required this.pageCount,
    required this.bookmarked,
    required this.lowLight,
    required this.onPage,
    required this.onPages,
    required this.onFind,
    required this.onBookmark,
    required this.onLowLight,
    required this.onView,
    super.key,
  });

  /// Without the system's own space at the bottom. A wide screen puts
  /// everything in one row, which leaves more of the page in landscape.
  static double heightFor(BuildContext context) =>
      _isWide(context) ? _rowHeight : _rowHeight + _sliderHeight;

  static const _rowHeight = 68.0;
  static const _sliderHeight = 48.0;

  static bool _isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 640;

  final int page;
  final int pageCount;

  /// The current page is marked.
  final bool bookmarked;
  final bool lowLight;
  final ValueChanged<int> onPage;
  final VoidCallback onPages;
  final VoidCallback onFind;
  final VoidCallback onBookmark;
  final VoidCallback onLowLight;
  final VoidCallback onView;

  @override
  State<ReaderBottomBar> createState() => _ReaderBottomBarState();
}

class _ReaderBottomBarState extends State<ReaderBottomBar> {
  /// While the thumb is held. The page follows when it is let go, so that the
  /// pages in between are not drawn.
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final wide = ReaderBottomBar._isWide(context);
    final buttons = [
      _BarButton(
        icon: Icons.auto_awesome_motion_outlined,
        label: l10n.readerPages,
        onPressed: widget.onPages,
      ),
      _BarButton(
        icon: Icons.search_rounded,
        label: l10n.search,
        onPressed: widget.onFind,
      ),
      _BarButton(
        icon: widget.bookmarked
            ? Icons.bookmark_rounded
            : Icons.bookmark_outline_rounded,
        label: l10n.bookmark,
        selected: widget.bookmarked,
        onPressed: widget.onBookmark,
      ),
      _BarButton(
        icon: widget.lowLight
            ? Icons.dark_mode_rounded
            : Icons.dark_mode_outlined,
        label: l10n.readerLowLight,
        selected: widget.lowLight,
        onPressed: widget.onLowLight,
      ),
      _BarButton(
        icon: Icons.tune_rounded,
        label: l10n.readerView,
        onPressed: widget.onView,
      ),
    ];
    return MediaQuery.withClampedTextScaling(
      // As on the tabs. The bar has a fixed height.
      maxScaleFactor: 1.3,
      child: Material(
        color: scheme.surfaceContainer,
        shape: Border(top: BorderSide(color: scheme.outlineVariant)),
        child: SafeArea(
          top: false,
          left: false,
          right: false,
          child: SizedBox(
            height: ReaderBottomBar.heightFor(context),
            child: wide
                ? Row(
                    children: [
                      Expanded(child: _slider(l10n)),
                      for (final button in buttons)
                        SizedBox(width: 76, child: button),
                    ],
                  )
                : Column(
                    children: [
                      SizedBox(
                        height: ReaderBottomBar._sliderHeight,
                        child: _slider(l10n),
                      ),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final button in buttons)
                              Expanded(child: button),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _slider(AppLocalizations l10n) {
    if (widget.pageCount < 2) return const SizedBox();
    final style = Theme.of(context).textTheme.labelMedium;
    final value = _dragged ?? widget.page.toDouble();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Text(l10n.readerPageShort(value.round()), style: style),
          ),
          Expanded(
            child: Slider(
              min: 1,
              max: widget.pageCount.toDouble(),
              value: value.clamp(1, widget.pageCount.toDouble()),
              semanticFormatterCallback: (value) =>
                  l10n.pageOf(value.round(), widget.pageCount),
              onChanged: (value) => setState(() => _dragged = value),
              onChangeEnd: (value) {
                setState(() => _dragged = null);
                widget.onPage(value.round());
              },
            ),
          ),
          ExcludeSemantics(child: Text('${widget.pageCount}', style: style)),
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// Only for a button that switches something on and off.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected ?? false
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurface;
    return Semantics(
      button: true,
      toggled: selected,
      child: InkWell(
        onTap: onPressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: Space.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium!.copyWith(
                fontSize: 12,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
