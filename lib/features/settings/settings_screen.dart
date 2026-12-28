import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/routes.dart';
import '../../app/theme/app_theme.dart';
import '../../core/widgets/choice_sheet.dart';
import '../../core/widgets/nizy_logo.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/settings_group.dart';
import '../../data/documents/document_repository.dart';
import '../../data/settings/settings_repository.dart';
import '../../l10n/app_localizations.dart';

final appVersionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);

/// Shows only settings that already work. Later phases add the rest.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = ref.watch(themePreferenceProvider);
    final outputs = ref.watch(outputsProvider).value?.length ?? 0;
    final version = ref.watch(appVersionProvider).value;
    final themeNames = {
      ThemePreference.system: l10n.themeSystem,
      ThemePreference.light: l10n.themeLight,
      ThemePreference.dark: l10n.themeDark,
    };

    return PageFrame(
      title: l10n.tabSettings,
      slivers: [
        SliverList.list(
          children: [
            SettingsGroup(
              title: l10n.settingsAppearance,
              rows: [
                SettingsRow(
                  title: l10n.settingsTheme,
                  value: themeNames[theme],
                  onTap: () async {
                    final choice = await showChoiceSheet(
                      context,
                      title: l10n.settingsTheme,
                      selected: theme,
                      options: themeNames,
                    );
                    if (choice == null || !context.mounted) return;
                    await ref
                        .read(themePreferenceProvider.notifier)
                        .select(choice);
                  },
                ),
              ],
            ),
            SettingsGroup(
              title: l10n.settingsStorage,
              rows: [
                SettingsRow(
                  title: l10n.outputs,
                  value: l10n.outputsCount(outputs),
                  onTap: () => context.push(Routes.outputs),
                ),
              ],
            ),
            SettingsGroup(
              title: l10n.settingsAbout,
              rows: [
                SettingsRow(
                  title: l10n.settingsLicences,
                  onTap: () => showLicensePage(
                    context: context,
                    useRootNavigator: true,
                    applicationName: l10n.appName,
                    applicationVersion: version,
                    applicationIcon: const Padding(
                      padding: EdgeInsets.all(Space.m),
                      child: NizyLogo(size: 64),
                    ),
                  ),
                ),
                if (version != null)
                  SettingsRow(title: l10n.settingsVersion, value: version),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
