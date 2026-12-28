import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Asks for one of [options]. Returns null when closed without a choice.
/// [note] says what the choice applies to.
Future<T?> showChoiceSheet<T extends Object>(
  BuildContext context, {
  required String title,
  required T selected,
  required Map<T, String> options,
  String? note,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Space.l),
        child: RadioGroup<T>(
          groupValue: selected,
          onChanged: (value) => Navigator.pop(context, value),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.xl,
                  0,
                  Space.xl,
                  Space.s,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.xl,
                    0,
                    Space.xl,
                    Space.s,
                  ),
                  child: Text(
                    note,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              for (final MapEntry(:key, :value) in options.entries)
                RadioListTile<T>(value: key, title: Text(value)),
            ],
          ),
        ),
      ),
    ),
  );
}
