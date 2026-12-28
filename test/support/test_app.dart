import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/app/app_links.dart';
import 'package:nizy_pdf/app/nizy_app.dart';
import 'package:nizy_pdf/app/router.dart';
import 'package:nizy_pdf/app/routes.dart';
import 'package:nizy_pdf/app/theme/app_theme.dart';
import 'package:nizy_pdf/data/ads/ad_service.dart';
import 'package:nizy_pdf/data/device/device.dart';
import 'package:nizy_pdf/data/documents/bookmark_repository.dart';
import 'package:nizy_pdf/data/documents/document_repository.dart';
import 'package:nizy_pdf/data/settings/settings_repository.dart';
import 'package:nizy_pdf/data/tools/tool_runner.dart';
import 'package:nizy_pdf/features/settings/settings_screen.dart';
import 'package:nizy_pdf/features/tools/images_setup.dart';
import 'package:nizy_pdf/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fake_ads.dart';
import 'fake_device.dart';
import 'library.dart';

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

/// The whole app. Pass [incoming] to start it from another app's file.
Future<Widget> buildApp({
  TestLibrary? library,
  String? incoming,
  List<String> pictures = const [],
  FakeDevice? device,
  AppLinks? links,
  FakeAds? ads,
}) async {
  library ??= TestLibrary();
  return ProviderScope(
    // A new key gives every call fresh providers, as a restart would.
    key: UniqueKey(),
    overrides: [
      settingsRepositoryProvider.overrideWithValue(await loadSettings()),
      appVersionProvider.overrideWith((ref) => '0.1.0'),
      deviceProvider.overrideWithValue(device ?? FakeDevice()),
      adServiceProvider.overrideWithValue(
        AdService(ads ?? FakeAds(size: null)),
      ),
      if (links != null) appLinksProvider.overrideWithValue(links),
      documentRepositoryProvider.overrideWithValue(library.documents),
      bookmarkRepositoryProvider.overrideWithValue(
        BookmarkRepository(library.database),
      ),
      documentAccessProvider.overrideWithValue(library.access),
      toolRunnerProvider.overrideWithValue(library.tools),
      pickImagesProvider.overrideWithValue(() async => pictures),
      if (incoming != null)
        initialLocationProvider.overrideWithValue(Routes.file(incoming)),
    ],
    child: const NizyApp(),
  );
}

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

/// Lets real work (files, the database, the PDF engine) and frames take turns.
/// `pumpAndSettle` alone does not wait for work outside the test's own clock.
Future<void> settle(WidgetTester tester, {int rounds = 12}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Scrolls to [finder], which a long list may not have built yet.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  for (final step in [-150.0, 150.0]) {
    for (var i = 0; i < 25 && finder.evaluate().isEmpty; i++) {
      await tester.drag(
        find.byType(Scrollable).hitTestable().last,
        Offset(0, step),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }
  await tester.ensureVisible(finder);
}
