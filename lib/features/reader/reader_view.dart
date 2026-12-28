import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../app/theme/app_theme.dart';
import '../../core/documents/document_actions.dart';
import '../../data/device/device.dart';
import '../../data/documents/bookmark_repository.dart';
import '../../data/documents/document_repository.dart';
import '../../data/documents/document_summary.dart';
import '../../data/documents/reading_view.dart';
import '../../data/settings/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import 'external_link.dart';
import 'find_bar.dart';
import 'navigation_sheet.dart';
import 'reader_bars.dart';
import 'reader_controller.dart';
import 'view_sheet.dart';

/// The pages of an open document, with controls that slide over them.
class ReaderView extends ConsumerStatefulWidget {
  const ReaderView({
    required this.target,
    required this.ready,
    required this.onLeave,
    super.key,
  });

  final ReaderTarget target;
  final ReaderReady ready;
  final VoidCallback onLeave;

  @override
  ConsumerState<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends ConsumerState<ReaderView> {
  static const _maximumMatches = 1000;

  final _viewer = PdfViewerController();
  late final PdfTextSearchSession _search;
  late int _page = widget.ready.firstPage;
  bool _controls = true;
  bool _finding = false;
  bool _printing = false;

  /// Pictures are turned dark too when the pages are nothing but pictures.
  bool _scanned = false;

  ReaderController get _controller =>
      ref.read(readerProvider(widget.target).notifier);
  ReadingView get _view => widget.ready.view;
  bool get _horizontal => _view.scrolling == PageScrolling.horizontal;
  int get _pageCount => widget.ready.document.pageCount;

  Duration get _motion => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 200);

  @override
  void initState() {
    super.initState();
    _search = PdfTextSearchSession(
      _viewer,
      useCompactText: true,
      onNavigateToMatch: (_, match) => _showMatch(match),
    );
    unawaited(_checkForScan());
  }

  @override
  void didUpdateWidget(ReaderView old) {
    super.didUpdateWidget(old);
    if (old.ready.view != _view) _fitAfterLayout(_page);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _checkForScan() async {
    final hasText = await widget.ready.document.hasText(near: _page);
    if (mounted && !hasText) setState(() => _scanned = true);
  }

  // Moving

  /// The zoom that pages start with.
  double _homeZoom(int page) {
    if (_horizontal && _view.fit == PageFit.width) {
      final matrix = _viewer.calcMatrixFitWidthForPage(pageNumber: page);
      if (matrix != null) return max(matrix.zoom, _viewer.minScale);
    }
    return _viewer.coverScale;
  }

  /// Shows [page] at the start zoom, once the viewer knows its new layout.
  void _fitAfterLayout(int page) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_viewer.isReady) return;
      final zoom = _homeZoom(page);
      if ((zoom - _viewer.currentZoom).abs() > 0.001) {
        await _viewer.setZoom(
          _viewer.layout.pageLayouts[page - 1].topCenter,
          zoom,
          duration: Duration.zero,
        );
      }
      if (mounted) await _goToPage(page);
    });
  }

  Future<void> _goToPage(int page) =>
      _viewer.goToPage(pageNumber: page, duration: Duration.zero);

  /// Follows an outline entry or a link inside the document.
  Future<void> _goToDestination(PdfDest dest) async {
    final page = dest.pageNumber;
    if (page < 1 || page > _pageCount) return;
    final values = dest.params;
    final top = switch (dest.command) {
      PdfDestCommand.xyz when values != null && values.length > 1 => values[1],
      PdfDestCommand.fitH || PdfDestCommand.fitBH
          when values != null && values.isNotEmpty =>
        values[0],
      _ => null,
    };
    // A height on the page means something else once the page is turned.
    if (top == null || _horizontal || _view.turns != 0) return _goToPage(page);
    // The zoom in the file is left out, because it assumes another screen.
    final matrix = _viewer.calcMatrixForDest(
      PdfDest(page, PdfDestCommand.xyz, [null, top, null]),
    );
    if (matrix == null) return _goToPage(page);
    matrix.setEntry(1, 3, matrix.entry(1, 3) + ReaderTopBar.height + Space.s);
    return _viewer.goTo(matrix, duration: Duration.zero);
  }

  Future<void> _showMatch(PdfTextSearchResult match) async {
    final area = _viewer.calcRectForRectInsidePage(
      pageNumber: match.pageNumber,
      rect: match.bounds,
    );
    if (_horizontal) {
      await _viewer.goToPage(
        pageNumber: match.pageNumber,
        duration: Duration.zero,
      );
      return _viewer.ensureVisible(area, margin: 50, duration: _motion);
    }
    final shown = Rect.fromPoints(
      _viewer.documentToLocal(area.topLeft),
      _viewer.documentToLocal(area.bottomRight),
    );
    final size = _viewer.viewSize;
    final free = Rect.fromLTRB(
      0,
      ReaderTopBar.height + Space.l,
      size.width,
      size.height - Space.xl,
    );
    if (shown.left >= free.left &&
        shown.top >= free.top &&
        shown.right <= free.right &&
        shown.bottom <= free.bottom) {
      return;
    }
    await _viewer.goTo(
      _viewer.calcMatrixFor(area.center, zoom: _viewer.currentZoom),
      duration: _motion,
    );
  }

  // Controls

  void _hideControls() {
    if (!_controls || _finding) return;
    // Someone using a screen reader could not find them again.
    if (MediaQuery.accessibleNavigationOf(context)) return;
    setState(() => _controls = false);
  }

  bool _onTap(
    BuildContext context,
    PdfViewerController viewer,
    PdfViewerGeneralTapHandlerDetails details,
  ) {
    switch (details.type) {
      case PdfViewerGeneralTapType.tap:
        // The first tap only ends the selection.
        if (viewer.textSelectionDelegate.hasSelectedText) return false;
        if (!_finding) setState(() => _controls = !_controls);
        return true;
      case PdfViewerGeneralTapType.doubleTap:
        final home = _homeZoom(_page);
        final zoomed = viewer.currentZoom > home * 1.05;
        unawaited(
          viewer.zoomOnLocalPosition(
            localPosition: details.localPosition,
            newZoom: zoomed ? home : home * 2.5,
            duration: _motion,
          ),
        );
        return true;
      case PdfViewerGeneralTapType.longPress:
        if (!widget.ready.document.allowsCopying) {
          _say(AppLocalizations.of(context).copyForbidden);
          return true;
        }
        // Nothing to select here, so there is no menu to show.
        return details.tapOn == PdfViewerPart.background;
      case PdfViewerGeneralTapType.secondaryTap:
        return false;
    }
  }

  void _say(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  void _onLink(PdfLink link) {
    if (link.dest case final dest?) {
      unawaited(_goToDestination(dest));
    } else if (link.url case final url?) {
      unawaited(openExternalLink(context, url));
    }
  }

  void _startFinding() => setState(() => _finding = true);

  void _stopFinding() {
    _search.resetTextSearch();
    setState(() {
      _finding = false;
      _controls = true;
    });
  }

  void _find(String words) {
    final pattern = findPattern(words);
    if (pattern == null) return _search.resetTextSearch();
    _search.startTextSearch(
      pattern,
      startPageNumber: _page,
      maxResults: _maximumMatches,
    );
  }

  Future<void> _step(int direction) async {
    final count = _search.matches.length;
    if (count == 0) return;
    final next = ((_search.currentIndex ?? -direction) + direction) % count;
    await _search.goToMatchOfIndex(next);
  }

  Future<void> _toggleBookmark() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final room = ReaderBottomBar.heightFor(context);
    final bookmarks = ref.read(bookmarkRepositoryProvider);
    final removed = await bookmarks.toggle(widget.ready.id, _page);
    // A second tap brings back a mark, but not the name it had.
    if (removed?.label == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.bookmarkRemoved),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(Space.l, 0, Space.l, room + Space.s),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => bookmarks.restore(removed!),
          ),
          persist: false,
        ),
      );
  }

  Future<DocumentSummary?> _summary() async {
    final documents = await ref.read(documentsProvider.future);
    return documents
        .where((document) => document.id == widget.ready.id)
        .firstOrNull;
  }

  Future<void> _openNavigation() => showNavigationSheet(
    context,
    documentId: widget.ready.id,
    document: widget.ready.document,
    page: _page,
    onPage: _goToPage,
    onDestination: _goToDestination,
  );

  Future<void> _onMenu(ReaderMenuItem item) async {
    switch (item) {
      case ReaderMenuItem.favourite:
        final document = await _summary();
        if (document != null && mounted) {
          await toggleFavourite(context, ref, document);
        }
      case ReaderMenuItem.print:
        if (!widget.ready.document.allowsPrinting) {
          return _say(AppLocalizations.of(context).printForbidden);
        }
        if (_printing) return;
        _printing = true;
        try {
          await guardDocument(context, _controller.print);
        } finally {
          _printing = false;
        }
      case ReaderMenuItem.information:
        final document = await _summary();
        if (document != null && mounted) {
          await showInformation(context, document);
        }
    }
  }

  Future<void> _share() => guardDocument(
    context,
    () => ref.read(documentRepositoryProvider).share(widget.ready.id),
  );

  @override
  Widget build(BuildContext context) {
    ref.watch(readingScreenProvider);
    final lowLight = ref.watch(lowLightProvider);
    final id = widget.ready.id;
    final bookmarked = ref.watch(
      bookmarksProvider(id).select(
        (list) => list.value?.any((mark) => mark.page == _page) ?? false,
      ),
    );
    final isFavourite = ref.watch(
      documentsProvider.select(
        (list) =>
            list.value?.any(
              (document) => document.id == id && document.isFavourite,
            ) ??
            false,
      ),
    );
    final shown = _controls || _finding;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return PopScope(
      // Back ends the search first. Opened from another app there is no screen
      // below, so Back goes Home.
      canPop: !_finding && context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _finding ? _stopFinding() : widget.onLeave();
      },
      child: SafeArea(
        bottom: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _pages(lowLight: lowLight, bottomInset: bottomInset),
            Align(
              alignment: Alignment.topCenter,
              child: SlidingBar(
                shown: shown,
                hiddenOffset: const Offset(0, -1),
                duration: _motion,
                child: _finding
                    ? FindBar(
                        search: _search,
                        hasText: widget.ready.document.hasText,
                        onChanged: _find,
                        onStep: _step,
                        onClose: _stopFinding,
                      )
                    : ReaderTopBar(
                        name: widget.ready.name,
                        page: _page,
                        pageCount: _pageCount,
                        isFavourite: isFavourite,
                        onLeave: widget.onLeave,
                        onShare: _share,
                        onMenu: _onMenu,
                      ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SlidingBar(
                shown: _controls && !_finding,
                hiddenOffset: const Offset(0, 1),
                duration: _motion,
                child: ReaderBottomBar(
                  page: _page,
                  pageCount: _pageCount,
                  bookmarked: bookmarked,
                  lowLight: lowLight,
                  onPage: _goToPage,
                  onPages: _openNavigation,
                  onFind: _startFinding,
                  onBookmark: _toggleBookmark,
                  onLowLight: () =>
                      ref.read(lowLightProvider.notifier).set(!lowLight),
                  onView: () => showViewSheet(context, widget.target),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pages({required bool lowLight, required double bottomInset}) {
    final document = widget.ready.document;
    final scheme = Theme.of(context).colorScheme;
    return PdfViewer(
      PdfDocumentRefDirect(
        document.pdf,
        autoDispose: false,
        key: PdfDocumentRefKey(document.label),
      ),
      controller: _viewer,
      initialPageNumber: widget.ready.firstPage,
      params: PdfViewerParams(
        backgroundColor: lowLight
            ? const Color(0xFF1B1B1B)
            : scheme.surfaceContainerHighest,
        darkMode: lowLight
            ? PdfDarkModeSettings(excludeImages: !_scanned)
            : null,
        layoutStrategy: SequentialPagesLayout(
          scrollDirection: _horizontal ? Axis.horizontal : Axis.vertical,
          fitMode: _horizontal || _view.fit == PageFit.page
              ? PdfFitMode.fit
              : PdfFitMode.fill,
        ),
        pageAnchor: _horizontal ? PdfPageAnchor.top : PdfPageAnchor.topCenter,
        paging: _horizontal ? PdfPaging(duration: _motion) : null,
        // Room to pull the first and last lines out from under the bars.
        boundaryMargin: _horizontal
            ? null
            : EdgeInsets.only(
                top: ReaderTopBar.height,
                bottom: ReaderBottomBar.heightFor(context) + bottomInset,
              ),
        scrollPhysics: PdfViewerParams.getScrollPhysics(context),
        pageDropShadow: const BoxShadow(
          color: Colors.black26,
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
        matchTextColor: const Color(0x80FACC15),
        activeMatchTextColor: const Color(0xA6F97316),
        pagePaintCallbacks: [_search.pageTextMatchPaintCallback],
        textSelectionParams: PdfTextSelectionParams(
          enabled: document.allowsCopying,
        ),
        linkHandlerParams: PdfLinkHandlerParams(
          onLinkTap: _onLink,
          linkColor: Colors.transparent,
        ),
        onGeneralTap: _onTap,
        onInteractionUpdate: (details) {
          if (details.focalPointDelta.distance > 1) _hideControls();
        },
        onViewerReady: (_, _) {
          _controller.firstPageShown();
          if (_horizontal) _fitAfterLayout(_page);
        },
        onViewSizeChanged: (_, old, _) {
          if (old != null && _horizontal) _fitAfterLayout(_page);
        },
        onPageChanged: (page) {
          if (page == null || page == _page) return;
          _controller.pageChanged(page);
          setState(() => _page = page);
        },
      ),
    );
  }
}
