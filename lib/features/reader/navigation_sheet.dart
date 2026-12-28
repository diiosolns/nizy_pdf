import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../app/theme/app_theme.dart';
import '../../data/pdf/pdf_engine.dart';
import '../../l10n/app_localizations.dart';
import 'bookmarks_tab.dart';

/// Pages, outline and bookmarks.
Future<void> showNavigationSheet(
  BuildContext context, {
  required int documentId,
  required OpenPdf document,
  required int page,
  required ValueChanged<int> onPage,
  required ValueChanged<PdfDest> onDestination,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    void goToPage(int page) {
      Navigator.pop(context);
      onPage(page);
    }

    return FractionallySizedBox(
      heightFactor: 0.85,
      child: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            MediaQuery.withClampedTextScaling(
              // Three tabs share the width of a small phone.
              maxScaleFactor: 1.3,
              child: TabBar(
                labelPadding: const EdgeInsets.symmetric(horizontal: Space.xs),
                tabs: [
                  Tab(text: l10n.readerPages),
                  Tab(text: l10n.outline),
                  Tab(text: l10n.bookmarks),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _PagesTab(document: document, page: page, onPage: goToPage),
                  _OutlineTab(
                    document: document,
                    onDestination: (dest) {
                      Navigator.pop(context);
                      onDestination(dest);
                    },
                  ),
                  BookmarksTab(
                    documentId: documentId,
                    pageCount: document.pageCount,
                    onPage: goToPage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  },
);

class _PagesTab extends StatefulWidget {
  const _PagesTab({
    required this.document,
    required this.page,
    required this.onPage,
  });

  final OpenPdf document;
  final int page;
  final ValueChanged<int> onPage;

  @override
  State<_PagesTab> createState() => _PagesTabState();
}

class _PagesTabState extends State<_PagesTab> {
  static const _cellWidth = 124.0;

  late final _number = TextEditingController(text: '${widget.page}');
  ScrollController? _scroll;
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    _scroll?.dispose();
    super.dispose();
  }

  void _go() {
    final page = int.tryParse(_number.text);
    final count = widget.document.pageCount;
    if (page == null || page < 1 || page > count) {
      setState(
        () => _error = AppLocalizations.of(context).goToPageInvalid(count),
      );
    } else {
      widget.onPage(page);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.l,
            Space.m,
            Space.l,
            Space.s,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _number,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.go,
                  onTap: () => _number.selection = TextSelection(
                    baseOffset: 0,
                    extentOffset: _number.text.length,
                  ),
                  onSubmitted: (_) => _go(),
                  decoration: InputDecoration(
                    labelText: l10n.goToPage(widget.document.pageCount),
                    errorText: _error,
                    errorMaxLines: 2,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: Space.m),
              FilledButton(onPressed: _go, child: Text(l10n.go)),
            ],
          ),
        ),
        Expanded(child: LayoutBuilder(builder: _grid)),
      ],
    );
  }

  Widget _grid(BuildContext context, BoxConstraints constraints) {
    final labelHeight = MediaQuery.textScalerOf(context).scale(13) * 1.35;
    const gap = Space.m;
    final width = constraints.maxWidth - 2 * Space.l;
    final columns = max(2, (width / _cellWidth).ceil());
    final cell = (width - gap * (columns - 1)) / columns;
    final height = cell * 1.36 + Space.s + labelHeight;
    final row = (widget.page - 1) ~/ columns;
    _scroll ??= ScrollController(initialScrollOffset: row * (height + gap));
    return GridView.builder(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(
        Space.l,
        Space.s,
        Space.l,
        Space.l + MediaQuery.viewPaddingOf(context).bottom,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: gap,
        mainAxisSpacing: gap,
        mainAxisExtent: height,
      ),
      itemCount: widget.document.pageCount,
      itemBuilder: (context, index) => _PageCell(
        document: widget.document,
        number: index + 1,
        current: index + 1 == widget.page,
        onTap: () => widget.onPage(index + 1),
      ),
    );
  }
}

class _PageCell extends StatelessWidget {
  const _PageCell({
    required this.document,
    required this.number,
    required this.current,
    required this.onTap,
  });

  final OpenPdf document;
  final int number;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: current,
      label: AppLocalizations.of(context).readerPageShort(number),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Space.s),
        child: Column(
          children: [
            Expanded(
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Space.s),
                  border: Border.all(
                    color: current ? scheme.primary : scheme.outlineVariant,
                    width: current ? 2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Space.xs),
                  child: PdfPageView(
                    document: document.pdf,
                    pageNumber: number,
                    decoration: const BoxDecoration(color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Space.s),
            Text(
              '$number',
              maxLines: 1,
              style: theme.textTheme.labelMedium!.copyWith(
                color: current ? scheme.onPrimaryContainer : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlineTab extends StatelessWidget {
  const _OutlineTab({required this.document, required this.onDestination});

  static const _deepestIndent = 5;

  final OpenPdf document;
  final ValueChanged<PdfDest> onDestination;

  static Iterable<({PdfOutlineNode node, int depth})> _flatten(
    List<PdfOutlineNode> nodes, [
    int depth = 0,
  ]) sync* {
    for (final node in nodes) {
      yield (node: node, depth: depth);
      yield* _flatten(node.children, depth + 1);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: document.outline,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      final entries = _flatten(snapshot.data ?? const []).toList();
      if (entries.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(Space.xl),
            child: Text(
              AppLocalizations.of(context).outlineEmpty,
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
      final theme = Theme.of(context);
      return ListView.builder(
        padding: EdgeInsets.only(
          bottom: Space.l + MediaQuery.viewPaddingOf(context).bottom,
        ),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final (:node, :depth) = entries[index];
          final dest = node.dest;
          return ListTile(
            contentPadding: EdgeInsetsDirectional.only(
              start: Space.xl + Space.l * min(depth, _deepestIndent),
              end: Space.xl,
            ),
            title: Text(
              node.title.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: depth == 0
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.bodyLarge,
            ),
            trailing: dest == null
                ? null
                : Text(
                    '${dest.pageNumber}',
                    style: theme.textTheme.labelMedium,
                  ),
            onTap: dest == null ? null : () => onDestination(dest),
          );
        },
      );
    },
  );
}
