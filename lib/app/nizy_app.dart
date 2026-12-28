import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/settings/settings_repository.dart';
import '../l10n/app_localizations.dart';
import '../l10n/pdf_texts.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class NizyApp extends ConsumerWidget {
  const NizyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: switch (ref.watch(themePreferenceProvider)) {
        ThemePreference.system => ThemeMode.system,
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
      },
      // Null follows the phone, and English when the phone uses another language.
      locale: switch (ref.watch(languagePreferenceProvider)) {
        LanguagePreference.system => null,
        final language => Locale(language.name),
      },
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        PdfTexts.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
