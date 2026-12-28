import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../data/pdf/tools/pdf_compression.dart';
import '../../data/tools/tool_runner.dart';
import '../../l10n/app_localizations.dart';
import 'tool_files.dart';
import 'tool_frame.dart';
import 'tool_jobs.dart';

class CompressSetup extends StatefulWidget {
  const CompressSetup({
    required this.file,
    required this.onChange,
    required this.onRun,
    super.key,
  });

  final ToolFile file;
  final VoidCallback onChange;
  final ValueChanged<ToolJob> onRun;

  @override
  State<CompressSetup> createState() => _CompressSetupState();
}

class _CompressSetupState extends State<CompressSetup> {
  PdfQuality _quality = PdfQuality.balanced;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ToolFile(:pdf, :name) = widget.file;
    return ToolFrame(
      action: l10n.toolCompress,
      note: l10n.compressNote,
      onAction: () =>
          widget.onRun(ToolJobs(l10n).compress(pdf, name, _quality)),
      slivers: [
        SliverList.list(
          children: [
            ToolFileCard(file: widget.file, onChange: widget.onChange),
            ToolHeading(l10n.compressQuality),
            RadioGroup<PdfQuality>(
              groupValue: _quality,
              onChanged: (quality) => setState(() => _quality = quality!),
              child: Column(
                children: [
                  for (final (quality, title, hint) in [
                    (PdfQuality.keep, l10n.compressKeep, l10n.compressKeepHint),
                    (
                      PdfQuality.balanced,
                      l10n.compressBalanced,
                      l10n.compressBalancedHint,
                    ),
                    (
                      PdfQuality.smallest,
                      l10n.compressSmallest,
                      l10n.compressSmallestHint,
                    ),
                  ])
                    ToolOption(
                      value: quality,
                      selected: quality == _quality,
                      title: title,
                      hint: hint,
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(
              l10n.compressTextNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}
