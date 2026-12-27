import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/app/nizy_app.dart';
import 'package:nizy_pdf/app/theme/app_theme.dart';
import 'package:nizy_pdf/data/settings/settings_repository.dart';
import 'package:nizy_pdf/features/settings/settings_screen.dart';
import 'package:nizy_pdf/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Replaces the stored preferences. Call [loadSettings] again to act as a
/// restart that keeps them.
void resetPreferences([Map<String, Object> values = const {}]) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(values);
}

Future<SettingsRepository> loadSettings() async => SettingsRepository(
  await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: SettingsRepository.keys,
    ),
  ),
);

Future<Widget> buildApp() async => ProviderScope(
  // A new key gives every call fresh providers, as a restart would.
  key: UniqueKey(),
  overrides: [
    settingsRepositoryProvider.overrideWithValue(await loadSettings()),
    appVersionProvider.overrideWith((ref) => '0.1.0'),
  ],
  child: const NizyApp(),
);

/// One view inside the app theme, without navigation.
Widget wrapView(Widget view, {bool dark = false}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: dark ? darkTheme : lightTheme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: view),
);

void setScreen(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}
