import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/choice_sheet.dart';
import '../../core/widgets/settings_group.dart';
import '../../data/pdf/tools/images_to_pdf.dart';
import '../../data/tools/tool_runner.dart';
import '../../l10n/app_localizations.dart';
import 'merge_setup.dart';
import 'tool_frame.dart';
import 'tool_jobs.dart';

/// Shows the system's picture picker, which needs no permission. Returns paths
/// of copies that belong to the app.
final pickImagesProvider = Provider<Future<List<String>> Function()>(
  (ref) => () async {
    final files = await ImagePicker().pickMultiImage(
      // Asking for more would make iOS ask for the whole photo library.
      requestFullMetadata: false,
    );
    return [for (final file in files) file.path];
  },
);

class ImagesSetup extends StatefulWidget {
  const ImagesSetup({
    required this.images,
    required this.onAdd,
    required this.onRemove,
    required this.onMove,
    required this.onRun,
    super.key,
  });

  final List<String> images;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final ReorderCallback onMove;
  final ValueChanged<ToolJob> onRun;

  @override
  State<ImagesSetup> createState() => _ImagesSetupState();
}

class _ImagesSetupState extends State<ImagesSetup> {
  ImagePageSize _size = ImagePageSize.a4;
  ImagePageOrientation _orientation = ImagePageOrientation.automatic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final images = widget.images;
    final sizes = {
      ImagePageSize.a4: l10n.imagesSizeA4,
      ImagePageSize.letter: l10n.imagesSizeLetter,
      ImagePageSize.image: l10n.imagesSizeImage,
    };
    final orientations = {
      ImagePageOrientation.automatic: l10n.imagesAutomatic,
      ImagePageOrientation.portrait: l10n.imagesPortrait,
      ImagePageOrientation.landscape: l10n.imagesLandscape,
    };
    return ToolFrame(
      action: l10n.imagesRun(images.length),
      note: l10n.imagesNote,
      onAction: () =>
          widget.onRun(ToolJobs(l10n).images([...images], _size, _orientation)),
      slivers: [
        SliverList.list(
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Column(
                children: [
                  SettingsRow(
                    title: l10n.imagesSize,
                    value: sizes[_size],
                    onTap: () async {
                      final size = await showChoiceSheet(
                        context,
                        title: l10n.imagesSize,
                        selected: _size,
                        options: sizes,
                      );
                      if (size != null && mounted) setState(() => _size = size);
                    },
                  ),
                  if (_size != ImagePageSize.image)
                    SettingsRow(
                      title: l10n.imagesOrientation,
                      value: orientations[_orientation],
                      onTap: () async {
                        final orientation = await showChoiceSheet(
                          context,
                          title: l10n.imagesOrientation,
                          selected: _orientation,
                          options: orientations,
                        );
                        if (orientation != null && mounted) {
                          setState(() => _orientation = orientation);
                        }
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.xl),
            Text(l10n.imagesHint, style: text.bodyLarge),
            const SizedBox(height: Space.m),
          ],
        ),
        SliverReorderableList(
          itemCount: images.length,
          onReorderItem: widget.onMove,
          itemBuilder: (context, index) {
            final name = l10n.imagesItem(index + 1);
            return Padding(
              key: ValueKey(images[index]),
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(
                  Space.m,
                  Space.s,
                  0,
                  Space.s,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.file(
                        File(images[index]),
                        width: 56,
                        height: 56,
                        // Twelve megapixels each would use up the memory.
                        cacheWidth: 168,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => const SizedBox.square(
                          dimension: 56,
                          child: Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.m),
                    Expanded(child: Text(name, style: text.titleSmall)),
                    IconButton(
                      onPressed: () => widget.onRemove(index),
                      tooltip: l10n.removeItem(name),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    DragHandle(index: index, label: l10n.mergeMove(name)),
                  ],
                ),
              ),
            );
          },
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: widget.onAdd,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.imagesAdd),
            ),
          ),
        ),
      ],
    );
  }
}
