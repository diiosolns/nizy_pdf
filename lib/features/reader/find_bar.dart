import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../app/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'reader_bars.dart';

/// Matches [words] in any case, also when a line ends between two of them.
/// Null when there is nothing to look for.
RegExp? findPattern(String words) {
  final parts = words.trim().split(RegExp(r'\s+'));
  if (parts.first.isEmpty) return null;
  return RegExp(
    parts.map(RegExp.escape).join(r'\s+'),
    caseSensitive: false,
    unicode: true,
  );
}

/// Searches the text of the open document.
class FindBar extends StatefulWidget {
  const FindBar({
    required this.search,
    required this.hasText,
    required this.onChanged,
    required this.onStep,
    required this.onClose,
    super.key,
  });

  final PdfTextSearchSession search;

  /// Whether the document has any text.
  final Future<bool> Function() hasText;
  final ValueChanged<String> onChanged;

  /// 1 for the next match and -1 for the previous one.
  final ValueChanged<int> onStep;
  final VoidCallback onClose;

  @override
  State<FindBar> createState() => _FindBarState();
}

class _FindBarState extends State<FindBar> {
  final _text = TextEditingController();
  bool _noText = false;

  @override
  void initState() {
    super.initState();
    widget.search.addListener(_onSearch);
  }

  @override
  void dispose() {
    widget.search.removeListener(_onSearch);
    _text.dispose();
    super.dispose();
  }

  void _onSearch() {
    if (!mounted) return;
    setState(() {});
    final search = widget.search;
    if (!_noText && search.isSearchComplete && search.matches.isEmpty) {
      _explain();
    }
  }

  Future<void> _explain() async {
    final hasText = await widget.hasText();
    if (mounted && !hasText) setState(() => _noText = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final search = widget.search;
    final count = search.matches.length;
    final done = search.isSearchComplete;
    final message = !done || count > 0
        ? null
        : _noText
        ? l10n.findNoText
        : l10n.findNothing;
    final total = search.isResultLimitReached ? '$count+' : '$count';
    return Material(
      color: theme.colorScheme.surfaceContainer,
      shape: Border(
        bottom: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: SizedBox(
              height: ReaderTopBar.height,
              child: Row(
                children: [
                  IconButton(
                    onPressed: widget.onClose,
                    tooltip: l10n.findClose,
                    icon: const Icon(Icons.close_rounded),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _text,
                      autofocus: true,
                      autocorrect: false,
                      textInputAction: TextInputAction.search,
                      onChanged: widget.onChanged,
                      onSubmitted: (_) => widget.onStep(1),
                      decoration: InputDecoration(
                        hintText: l10n.findHint,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (count > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.s),
                      child: Semantics(
                        liveRegion: true,
                        // Gets smaller before the search words lose their room.
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 96),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l10n.findPosition(
                                (search.currentIndex ?? 0) + 1,
                                total,
                              ),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ),
                    ),
                  IconButton(
                    onPressed: count == 0 ? null : () => widget.onStep(-1),
                    tooltip: l10n.findPrevious,
                    icon: const Icon(Icons.keyboard_arrow_up_rounded),
                  ),
                  IconButton(
                    onPressed: count == 0 ? null : () => widget.onStep(1),
                    tooltip: l10n.findNext,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                ],
              ),
            ),
          ),
          if (search.isSearching)
            LinearProgressIndicator(value: search.searchProgress, minHeight: 2),
          if (message != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.l,
                Space.xs,
                Space.l,
                Space.m,
              ),
              child: Semantics(
                liveRegion: true,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(message, style: theme.textTheme.bodySmall),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
