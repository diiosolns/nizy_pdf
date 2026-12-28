import 'package:material_ui/material_ui.dart';

import '../../data/tools/pdf_tool.dart';
import '../../l10n/app_localizations.dart';

/// How a tool is shown: on its card, as the title of its screen, and before a
/// file is chosen.
({IconData icon, String title, String hint, String start}) describeTool(
  PdfTool tool,
  AppLocalizations l10n,
) => switch (tool) {
  PdfTool.merge => (
    icon: Icons.call_merge_rounded,
    title: l10n.toolMerge,
    hint: l10n.toolMergeHint,
    start: l10n.toolStartMerge,
  ),
  PdfTool.split => (
    icon: Icons.horizontal_split_outlined,
    title: l10n.toolSplit,
    hint: l10n.toolSplitHint,
    start: l10n.toolStartSplit,
  ),
  PdfTool.extract => (
    icon: Icons.file_download_outlined,
    title: l10n.toolExtract,
    hint: l10n.toolExtractHint,
    start: l10n.toolStartExtract,
  ),
  PdfTool.images => (
    icon: Icons.image_outlined,
    title: l10n.toolImages,
    hint: l10n.toolImagesHint,
    start: l10n.toolStartImages,
  ),
  PdfTool.rotate => (
    icon: Icons.rotate_right_rounded,
    title: l10n.toolRotate,
    hint: l10n.toolRotateHint,
    start: l10n.toolStartRotate,
  ),
  PdfTool.remove => (
    icon: Icons.delete_outline_rounded,
    title: l10n.toolRemove,
    hint: l10n.toolRemoveHint,
    start: l10n.toolStartRemove,
  ),
  PdfTool.compress => (
    icon: Icons.compress_rounded,
    title: l10n.toolCompress,
    hint: l10n.toolCompressHint,
    start: l10n.toolStartCompress,
  ),
};
