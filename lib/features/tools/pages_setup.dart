import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../data/tools/pdf_tool.dart';
import '../../data/tools/tool_runner.dart';
import '../../l10n/app_localizations.dart';
import 'page_picker.dart';
import 'page_ranges.dart';
import 'tool_files.dart';
import 'tool_frame.dart';
import 'tool_jobs.dart';

/// Choosing pages to extract, rotate or remove: typed, tapped, or both.
class PagesSetup extends StatefulWidget {
  const PagesSetup({
    required this.tool,
    required this.file,
    required this.onChange,
    required this.onRun,
    super.key,
  });

  final PdfTool tool;
  final ToolFile file;
  final VoidCallback onChange;
  final ValueChanged<ToolJob> onRun;

  @override
  State<PagesSetup> createState() => _PagesSetupState();
}

class _PagesSetupState extends State<PagesSetup> {
  final _text = TextEditingController();
  Set<int> _pages = {};
  bool _invalid = false;
  int _turns = 1;

  int get _count => widget.file.pdf.pageCount;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final ranges = parsePageRanges(text, _count);
    setState(() {
      _invalid = ranges == null;
      _pages = {
        for (final range in ranges ?? const <PageRange>[])
          for (var page = range.first; page <= range.last; page++) page,
      };
    });
  }

  void _choose(Set<int> pages) => setState(() {
    _pages = pages;
    _invalid = false;
    _text.text = formatPages(pages);
  });

  void _tapped(int page) => _choose(
    _pages.contains(page) ? _pages.difference({page}) : {..._pages, page},
  );

  void _run() {
    final jobs = ToolJobs(AppLocalizations.of(context));
    final ToolFile(:pdf, :name) = widget.file;
    widget.onRun(switch (widget.tool) {
      PdfTool.rotate => jobs.rotate(pdf, name, _pages, _turns),
      PdfTool.remove => jobs.remove(pdf, name, _pages),
      _ => jobs.extract(pdf, name, _pages),
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final removing = widget.tool == PdfTool.remove;
    final rotating = widget.tool == PdfTool.rotate;
    final chosen = _pages.length;
    final nothingLeft = removing && chosen == _count;
    return ToolFrame(
      action: switch (widget.tool) {
        PdfTool.rotate => l10n.rotateRun(chosen),
        PdfTool.remove => l10n.removeRun(chosen),
        _ => l10n.extractRun(chosen),
      },
      note: nothingLeft
          ? l10n.removeAllPages
          : removing && chosen > 0
          ? l10n.removeLeft(_count - chosen)
          : l10n.saveNewFile,
      onAction: chosen == 0 || nothingLeft ? null : _run,
      slivers: [
        SliverList.list(
          children: [
            ToolFileCard(file: widget.file, onChange: widget.onChange),
            if (rotating) ...[
              ToolHeading(l10n.rotateBy),
              Row(
                children: [
                  for (final turns in [1, 2, 3]) ...[
                    if (turns > 1) const SizedBox(width: Space.s),
                    Expanded(
                      child: _TurnButton(
                        turns: turns,
                        selected: turns == _turns,
                        onTap: () => setState(() => _turns = turns),
                      ),
                    ),
                  ],
                ],
              ),
            ],
            const SizedBox(height: Space.xl),
            TextField(
              controller: _text,
              onChanged: _typed,
              autocorrect: false,
              // A number pad has no comma on some phones.
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(
                labelText: l10n.pagesField,
                errorText: _invalid ? l10n.pagesInvalid(_count) : null,
                errorMaxLines: 3,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: Space.s),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    chosen == 0 ? l10n.pagesTap : l10n.pagesSelected(chosen),
                    style: text.bodySmall,
                  ),
                ),
                if (!removing)
                  TextButton(
                    onPressed: () => _choose(
                      chosen == _count
                          ? {}
                          : {for (var page = 1; page <= _count; page++) page},
                    ),
                    child: Text(
                      chosen == _count ? l10n.pagesNone : l10n.pagesAll,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Space.s),
          ],
        ),
        PagePicker(
          pdf: widget.file.pdf,
          chosen: _pages,
          onTap: _tapped,
          mark: removing ? PageMark.remove : PageMark.keep,
          turns: rotating ? _turns : 0,
        ),
      ],
    );
  }
}

class _TurnButton extends StatelessWidget {
  const _TurnButton({
    required this.turns,
    required this.selected,
    required this.onTap,
  });

  final int turns;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: selected ? scheme.primaryContainer : null,
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: 2,
          ),
        ),
        child: Text(AppLocalizations.of(context).rotateDegrees(turns * 90)),
      ),
    );
  }
}
