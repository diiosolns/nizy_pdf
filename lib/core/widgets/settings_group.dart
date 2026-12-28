import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import 'app_card.dart';

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.title, required this.rows, super.key});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xs, 0, Space.xs, Space.s),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: Column(children: rows),
          ),
        ],
      ),
    );
  }
}

/// One setting. Without [onTap] it only shows information.
class SettingsRow extends StatelessWidget {
  const SettingsRow({required this.title, this.value, this.onTap, super.key});

  final String title;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.l,
            vertical: Space.m,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 28),
            child: Row(
              children: [
                Expanded(
                  // The value moves below the title when both do not fit.
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: Space.m,
                    children: [
                      Text(title, style: theme.textTheme.bodyLarge),
                      if (value != null)
                        Text(
                          value!,
                          style: theme.textTheme.bodyLarge!.copyWith(
                            color: secondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: Space.s),
                  Icon(Icons.chevron_right_rounded, color: secondary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A setting that is on or off. The whole row switches it.
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    required this.title,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
    value: value,
    onChanged: onChanged,
    contentPadding: const EdgeInsets.only(left: Space.l, right: Space.m),
  );
}
