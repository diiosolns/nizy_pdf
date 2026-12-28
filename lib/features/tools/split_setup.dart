import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../data/tools/tool_runner.dart';
import '../../l10n/app_localizations.dart';
import 'page_ranges.dart';
import 'tool_files.dart';
import 'tool_frame.dart';
import 'tool_jobs.dart';

/// More files than this at once would bury the user's other files.
const mostSplitFiles = 50;

enum _Way { ranges, every }

class SplitSetup extends StatefulWidget {
  const SplitSetup({
    required this.file,
    required this.onChange,
    required this.onRun,
    super.key,
  });

  final ToolFile file;
  final VoidCallback onChange;
  final ValueChanged<ToolJob> onRun;

  @override
  State<SplitSetup> createState() => _SplitSetupState();
}

class _SplitSetupState extends State<SplitSetup> {
  /// Previews of the files that will be made.
  static const _previews = 6;

  final _ranges = TextEditingController();
  final _every = TextEditingController(text: '1');
  _Way _way = _Way.ranges;

  int get _count => widget.file.pdf.pageCount;

  @override
  void dispose() {
    _ranges.dispose();
    _every.dispose();
    super.dispose();
  }

  /// Null when the input makes no sense.
  List<PageRange>? _plan() {
    if (_way == _Way.ranges) return parsePageRanges(_ranges.text, _count);
    final size = int.tryParse(_every.text);
    if (_every.text.isEmpty) return const [];
    // One file with every page would not be a split.
    if (size == null || size < 1 || size > max(1, _count - 1)) return null;
    return rangesOf(size, _count);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final plan = _plan();
    final files = plan?.length ?? 0;
    final tooMany = files > mostSplitFiles;
    final included = {
      for (final range in plan ?? const <PageRange>[])
        for (var page = range.first; page <= range.last; page++) page,
    };
    final left = [
      for (var page = 1; page <= _count; page++)
        if (!included.contains(page)) page,
    ];
    return ToolFrame(
      action: l10n.splitRun(tooMany ? 0 : files),
      note: tooMany
          ? l10n.splitTooMany(files, mostSplitFiles)
          : files > 0 && left.isNotEmpty
          ? l10n.splitMissing(formatPages(left))
          : l10n.saveNewFile,
      onAction: files == 0 || tooMany
          ? null
          : () => widget.onRun(
              ToolJobs(l10n).split(widget.file.pdf, widget.file.name, plan!),
            ),
      slivers: [
        SliverList.list(
          children: [
            ToolFileCard(file: widget.file, onChange: widget.onChange),
            ToolHeading(l10n.splitBy),
            RadioGroup<_Way>(
              groupValue: _way,
              onChanged: (way) => setState(() => _way = way!),
              child: Column(
                children: [
                  ToolOption(
                    value: _Way.ranges,
                    selected: _way == _Way.ranges,
                    title: l10n.splitRanges,
                    hint: l10n.splitRangesHint,
                  ),
                  ToolOption(
                    value: _Way.every,
                    selected: _way == _Way.every,
                    title: l10n.splitEvery,
                    hint: l10n.splitEveryHint,
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.s),
            if (_way == _Way.ranges)
              TextField(
                key: const ValueKey(_Way.ranges),
                controller: _ranges,
                onChanged: (_) => setState(() {}),
                autocorrect: false,
                // A number pad has no comma on some phones.
                keyboardType: TextInputType.datetime,
                decoration: InputDecoration(
                  labelText: l10n.splitRangesField,
                  errorText: plan == null ? l10n.pagesInvalid(_count) : null,
                  errorMaxLines: 3,
                  border: const OutlineInputBorder(),
                ),
              )
            else
              TextField(
                key: const ValueKey(_Way.every),
                controller: _every,
                onChanged: (_) => setState(() {}),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.splitEveryField,
                  errorText: plan == null
                      ? l10n.splitEveryInvalid(max(1, _count - 1))
                      : null,
                  errorMaxLines: 3,
                  border: const OutlineInputBorder(),
                ),
              ),
            const SizedBox(height: Space.l),
            for (final (index, range)
                in (plan ?? const <PageRange>[]).take(_previews).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.xs),
                child: Text(
                  l10n.splitFile(
                    index + 1,
                    l10n.pageSpan(
                      range.last - range.first + 1,
                      formatRange(range),
                    ),
                  ),
                  style: text.bodySmall,
                ),
              ),
            if (files > _previews) Text('…', style: text.bodySmall),
          ],
        ),
      ],
    );
  }
}
