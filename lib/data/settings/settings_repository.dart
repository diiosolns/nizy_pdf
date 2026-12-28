import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../documents/document_sort.dart';
import '../documents/reading_view.dart';

enum ThemePreference { system, light, dark }

/// The languages the app has texts for. The names are language codes.
enum LanguagePreference { system, en, sw }

/// Simple preferences. Documents and reading positions belong in the database.
class SettingsRepository {
  SettingsRepository(this._preferences);

  static const _languageKey = 'language';
  static const _themeKey = 'theme';
  static const _gridKey = 'show_grid';
  static const _sortFieldKey = 'sort_field';
  static const _sortAscendingKey = 'sort_ascending';
  static const _lowLightKey = 'low_light';
  static const _scrollingKey = 'scrolling';
  static const _fitKey = 'fit';
  static const _resumeKey = 'resume';
  static const _keepScreenOnKey = 'keep_screen_on';
  static const keys = {
    _languageKey,
    _themeKey,
    _gridKey,
    _sortFieldKey,
    _sortAscendingKey,
    _lowLightKey,
    _scrollingKey,
    _fitKey,
    _resumeKey,
    _keepScreenOnKey,
  };

  final SharedPreferencesWithCache _preferences;

  /// An unknown stored name counts as no choice.
  T _choice<T extends Enum>(String key, List<T> values) =>
      values.asNameMap()[_preferences.getString(key)] ?? values.first;

  LanguagePreference get language =>
      _choice(_languageKey, LanguagePreference.values);

  Future<void> setLanguage(LanguagePreference value) =>
      _preferences.setString(_languageKey, value.name);

  ThemePreference get theme => _choice(_themeKey, ThemePreference.values);

  Future<void> setTheme(ThemePreference value) =>
      _preferences.setString(_themeKey, value.name);

  bool get showGrid => _preferences.getBool(_gridKey) ?? false;

  Future<void> setShowGrid(bool value) => _preferences.setBool(_gridKey, value);

  bool get lowLight => _preferences.getBool(_lowLightKey) ?? false;

  Future<void> setLowLight(bool value) =>
      _preferences.setBool(_lowLightKey, value);

  PageScrolling get scrolling => _choice(_scrollingKey, PageScrolling.values);

  Future<void> setScrolling(PageScrolling value) =>
      _preferences.setString(_scrollingKey, value.name);

  PageFit get fit => _choice(_fitKey, PageFit.values);

  Future<void> setFit(PageFit value) =>
      _preferences.setString(_fitKey, value.name);

  bool get resume => _preferences.getBool(_resumeKey) ?? true;

  Future<void> setResume(bool value) => _preferences.setBool(_resumeKey, value);

  bool get keepScreenOn => _preferences.getBool(_keepScreenOnKey) ?? false;

  Future<void> setKeepScreenOn(bool value) =>
      _preferences.setBool(_keepScreenOnKey, value);

  DocumentSort get sort {
    final field = SortField.values
        .asNameMap()[_preferences.getString(_sortFieldKey)];
    final ascending = _preferences.getBool(_sortAscendingKey);
    return field == null || ascending == null
        ? DocumentSort.standard
        : DocumentSort(field, ascending: ascending);
  }

  Future<void> setSort(DocumentSort value) async {
    await _preferences.setString(_sortFieldKey, value.field.name);
    await _preferences.setBool(_sortAscendingKey, value.ascending);
  }
}

/// Overridden in `main` once the preferences are loaded.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError('settingsRepositoryProvider not set'),
);

/// One setting: read once, then changed on screen and in storage together.
class SettingController<T> extends Notifier<T> {
  SettingController(this._read, this._write);

  final T Function(SettingsRepository settings) _read;
  final Future<void> Function(SettingsRepository settings, T value) _write;

  @override
  T build() => _read(ref.watch(settingsRepositoryProvider));

  Future<void> set(T value) {
    state = value;
    return _write(ref.read(settingsRepositoryProvider), value);
  }
}

typedef SettingProvider<T> = NotifierProvider<SettingController<T>, T>;

SettingProvider<T> _setting<T>(
  T Function(SettingsRepository settings) read,
  Future<void> Function(SettingsRepository settings, T value) write,
) => NotifierProvider(() => SettingController(read, write));

final languagePreferenceProvider = _setting(
  (settings) => settings.language,
  (settings, value) => settings.setLanguage(value),
);

final themePreferenceProvider = _setting(
  (settings) => settings.theme,
  (settings, value) => settings.setTheme(value),
);

/// Grid instead of list on Home.
final showGridProvider = _setting(
  (settings) => settings.showGrid,
  (settings, value) => settings.setShowGrid(value),
);

final documentSortProvider = _setting(
  (settings) => settings.sort,
  (settings, value) => settings.setSort(value),
);

/// Dark pages in the reader, for every document.
final lowLightProvider = _setting(
  (settings) => settings.lowLight,
  (settings, value) => settings.setLowLight(value),
);

/// For documents without a choice of their own.
final scrollingProvider = _setting(
  (settings) => settings.scrolling,
  (settings, value) => settings.setScrolling(value),
);

/// For documents without a choice of their own.
final fitProvider = _setting(
  (settings) => settings.fit,
  (settings, value) => settings.setFit(value),
);

/// Open documents where the reader stopped, not on the first page.
final resumeProvider = _setting(
  (settings) => settings.resume,
  (settings, value) => settings.setResume(value),
);

final keepScreenOnProvider = _setting(
  (settings) => settings.keepScreenOn,
  (settings, value) => settings.setKeepScreenOn(value),
);
