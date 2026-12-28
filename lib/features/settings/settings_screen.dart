import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/app_links.dart';
import '../../app/routes.dart';
import '../../app/theme/app_theme.dart';
import '../../core/format/document_format.dart';
import '../../core/widgets/choice_sheet.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/nizy_logo.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/settings_group.dart';
import '../../data/ads/ad_service.dart';
import '../../data/device/device.dart';
import '../../data/documents/document_repository.dart';
import '../../data/documents/reading_view.dart';
import '../../data/settings/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import 'open_address.dart';

final appVersionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);

/// Shows only settings that already work.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PageFrame(
      title: l10n.tabSettings,
      slivers: [
        SliverList.list(
          children: [
            SettingsGroup(
              title: l10n.settingsAppearance,
              rows: [
                _choice(
                  context,
                  ref,
                  title: l10n.settingsLanguage,
                  setting: languagePreferenceProvider,
                  options: {
                    LanguagePreference.system: l10n.languageSystem,
                    // Each language under its own name, so that everyone can
                    // find the way back.
                    LanguagePreference.en: 'English',
                    LanguagePreference.sw: 'Kiswahili',
                  },
                ),
                _choice(
                  context,
                  ref,
                  title: l10n.settingsTheme,
                  setting: themePreferenceProvider,
                  options: {
                    ThemePreference.system: l10n.themeSystem,
                    ThemePreference.light: l10n.themeLight,
                    ThemePreference.dark: l10n.themeDark,
                  },
                ),
              ],
            ),
            SettingsGroup(
              title: l10n.settingsReading,
              rows: [
                _choice(
                  context,
                  ref,
                  title: l10n.viewScrolling,
                  note: l10n.settingsViewNote,
                  setting: scrollingProvider,
                  options: {
                    PageScrolling.vertical: l10n.viewVertical,
                    PageScrolling.horizontal: l10n.viewHorizontal,
                  },
                ),
                _choice(
                  context,
                  ref,
                  title: l10n.viewZoom,
                  note: l10n.settingsViewNote,
                  setting: fitProvider,
                  options: {
                    PageFit.width: l10n.viewFitWidth,
                    PageFit.page: l10n.viewFitPage,
                  },
                ),
                _switch(ref, l10n.settingsResume, resumeProvider),
                _switch(ref, l10n.settingsKeepScreenOn, keepScreenOnProvider),
              ],
            ),
            _storage(context, ref),
            SettingsGroup(
              title: l10n.settingsPrivacy,
              rows: [
                SettingsRow(
                  title: l10n.privacyPolicy,
                  onTap: () => context.push(Routes.privacy),
                ),
                // Only where the law asks for it.
                if (ref.watch(adChoicesProvider).value ?? false)
                  SettingsRow(
                    title: l10n.adChoices,
                    onTap: () => _showAdChoices(context, ref),
                  ),
              ],
            ),
            _about(context, ref),
          ],
        ),
      ],
    );
  }

  Widget _choice<T extends Object>(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required SettingProvider<T> setting,
    required Map<T, String> options,
    String? note,
  }) {
    final selected = ref.watch(setting);
    return SettingsRow(
      title: title,
      value: options[selected],
      onTap: () async {
        final choice = await showChoiceSheet(
          context,
          title: title,
          note: note,
          selected: selected,
          options: options,
        );
        if (choice == null || !context.mounted) return;
        await ref.read(setting.notifier).set(choice);
      },
    );
  }

  Widget _switch(WidgetRef ref, String title, SettingProvider<bool> setting) =>
      SettingsSwitch(
        title: title,
        value: ref.watch(setting),
        onChanged: (value) => ref.read(setting.notifier).set(value),
      );

  Widget _storage(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final outputs = ref.watch(outputsProvider).value?.length ?? 0;
    final thumbnails = ref.watch(thumbnailSizeProvider).value ?? 0;
    final recent = ref.watch(
      documentsProvider.select(
        (list) =>
            list.value?.where((document) => document.inHistory).length ?? 0,
      ),
    );
    return SettingsGroup(
      title: l10n.settingsStorage,
      rows: [
        SettingsRow(
          title: l10n.outputs,
          value: l10n.outputsCount(outputs),
          onTap: () => context.push(Routes.outputs),
        ),
        // Without anything to clear, these only say so.
        SettingsRow(
          title: l10n.clearThumbnails,
          value: formatFileSize(thumbnails, l10n.localeName),
          onTap: thumbnails == 0 ? null : () => _clearThumbnails(context, ref),
        ),
        SettingsRow(
          title: l10n.clearHistory,
          value: l10n.outputsCount(recent),
          onTap: recent == 0 ? null : () => _clearHistory(context, ref),
        ),
      ],
    );
  }

  Future<void> _clearThumbnails(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final documents = ref.read(documentRepositoryProvider);
    final confirmed = await confirm(
      context,
      title: l10n.clearThumbnailsTitle,
      body: l10n.clearThumbnailsBody,
      action: l10n.clear,
    );
    if (!confirmed) return;
    await documents.clearThumbnails();
    if (context.mounted) ref.invalidate(thumbnailSizeProvider);
    _say(messenger, l10n.clearThumbnailsDone);
  }

  Future<void> _showAdChoices(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(adServiceProvider).showChoices();
    } on Object {
      _say(messenger, l10n.adChoicesFailed);
    }
  }

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final documents = ref.read(documentRepositoryProvider);
    final losses = await documents.historyLosses();
    if (!context.mounted) return;
    final confirmed = await confirm(
      context,
      title: l10n.clearHistoryTitle,
      body: [
        l10n.clearHistoryBody,
        if (losses.copies > 0) l10n.clearHistoryCopies(losses.copies),
        if (losses.bookmarks > 0) l10n.clearHistoryBookmarks(losses.bookmarks),
      ].join('\n\n'),
      action: l10n.clear,
    );
    if (!confirmed) return;
    await documents.clearHistory();
    if (context.mounted) ref.invalidate(thumbnailSizeProvider);
    _say(messenger, l10n.clearHistoryDone);
  }

  static void _say(ScaffoldMessengerState messenger, String message) =>
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));

  Widget _about(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final version = ref.watch(appVersionProvider).value;
    final links = ref.watch(appLinksProvider);
    return SettingsGroup(
      title: l10n.settingsAbout,
      rows: [
        if (links.rating case final page?)
          SettingsRow(
            title: l10n.settingsRate,
            onTap: () => openAddress(context, Uri.parse(page)),
          ),
        if (links.store case final page?)
          SettingsRow(
            title: l10n.settingsShareApp,
            onTap: () =>
                ref.read(deviceProvider).shareText(l10n.shareAppText(page)),
          ),
        if (links.contactEmail case final email?)
          SettingsRow(
            title: l10n.settingsContact,
            onTap: () => openAddress(
              context,
              Uri(
                scheme: 'mailto',
                path: email,
                // Written out, because Uri would turn the spaces into plus signs.
                query:
                    'subject=${Uri.encodeComponent('Nizy PDF ${version ?? ''}'.trim())}',
              ),
            ),
          ),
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
    );
  }
}
