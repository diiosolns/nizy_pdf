import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../data/documents/reading_view.dart';
import '../../l10n/app_localizations.dart';
import 'reader_controller.dart';

/// How the open document is shown. Every choice works at once.
Future<void> showViewSheet(BuildContext context, ReaderTarget target) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      // Lets the change show behind the sheet.
      barrierColor: Colors.black26,
      builder: (context) => _ViewSheet(target),
    );

class _ViewSheet extends ConsumerWidget {
  const _ViewSheet(this.target);

  final ReaderTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(readerProvider(target));
    if (state is! ReaderReady) return const SizedBox();
    final view = state.view;
    void show(ReadingView view) =>
        ref.read(readerProvider(target).notifier).show(view);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.s, Space.xl, 0),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
    Widget turn(String label, String spoken, IconData icon, int by) => Expanded(
      child: OutlinedButton.icon(
        onPressed: () => show(view.copyWith(turns: view.turns + by)),
        icon: Icon(icon),
        label: Text(label, semanticsLabel: spoken),
      ),
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            heading(l10n.viewScrolling),
            RadioGroup<PageScrolling>(
              groupValue: view.scrolling,
              onChanged: (value) => show(view.copyWith(scrolling: value)),
              child: Column(
                children: [
                  RadioListTile(
                    value: PageScrolling.vertical,
                    title: Text(l10n.viewVertical),
                  ),
                  RadioListTile(
                    value: PageScrolling.horizontal,
                    title: Text(l10n.viewHorizontal),
                  ),
                ],
              ),
            ),
            heading(l10n.viewZoom),
            RadioGroup<PageFit>(
              groupValue: view.fit,
              onChanged: (value) => show(view.copyWith(fit: value)),
              child: Column(
                children: [
                  RadioListTile(
                    value: PageFit.width,
                    title: Text(l10n.viewFitWidth),
                  ),
                  RadioListTile(
                    value: PageFit.page,
                    title: Text(l10n.viewFitPage),
                  ),
                ],
              ),
            ),
            heading(l10n.viewRotate),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                Space.m,
                Space.xl,
                0,
              ),
              child: Row(
                children: [
                  turn(
                    l10n.viewRotateLeft,
                    l10n.viewRotateLeftLabel,
                    Icons.rotate_left_rounded,
                    -1,
                  ),
                  const SizedBox(width: Space.m),
                  turn(
                    l10n.viewRotateRight,
                    l10n.viewRotateRightLabel,
                    Icons.rotate_right_rounded,
                    1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
