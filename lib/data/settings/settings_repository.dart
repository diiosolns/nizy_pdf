import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../documents/document_sort.dart';

enum ThemePreference { system, light, dark }

/// Simple preferences. Documents and reading positions belong in the database.
class SettingsRepository {
  SettingsRepository(this._preferences);

  static const _themeKey = 'theme';
  static const _gridKey = 'show_grid';
  static const _sortFieldKey = 'sort_field';
  static const _sortAscendingKey = 'sort_ascending';
  static const _lowLightKey = 'low_light';
  static const keys = {
    _themeKey,
    _gridKey,
    _sortFieldKey,
    _sortAscendingKey,
    _lowLightKey,
  };

  final SharedPreferencesWithCache _preferences;

  ThemePreference get theme =>
      ThemePreference.values.asNameMap()[_preferences.getString(_themeKey)] ??
      ThemePreference.system;

  Future<void> setTheme(ThemePreference value) =>
      _preferences.setString(_themeKey, value.name);

  bool get showGrid => _preferences.getBool(_gridKey) ?? false;

  Future<void> setShowGrid(bool value) => _preferences.setBool(_gridKey, value);

  bool get lowLight => _preferences.getBool(_lowLightKey) ?? false;

  Future<void> setLowLight(bool value) =>
      _preferences.setBool(_lowLightKey, value);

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

final themePreferenceProvider =
    NotifierProvider<ThemePreferenceController, ThemePreference>(
      ThemePreferenceController.new,
    );

class ThemePreferenceController extends Notifier<ThemePreference> {
  @override
  ThemePreference build() => ref.watch(settingsRepositoryProvider).theme;

  Future<void> select(ThemePreference value) {
    state = value;
    return ref.read(settingsRepositoryProvider).setTheme(value);
  }
}

/// Grid instead of list on Home.
final showGridProvider = NotifierProvider<ShowGridController, bool>(
  ShowGridController.new,
);

class ShowGridController extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsRepositoryProvider).showGrid;

  Future<void> set(bool value) {
    state = value;
    return ref.read(settingsRepositoryProvider).setShowGrid(value);
  }
}

/// Dark pages in the reader, for every document.
final lowLightProvider = NotifierProvider<LowLightController, bool>(
  LowLightController.new,
);

class LowLightController extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsRepositoryProvider).lowLight;

  Future<void> set(bool value) {
    state = value;
    return ref.read(settingsRepositoryProvider).setLowLight(value);
  }
}

final documentSortProvider =
    NotifierProvider<DocumentSortController, DocumentSort>(
      DocumentSortController.new,
    );

class DocumentSortController extends Notifier<DocumentSort> {
  @override
  DocumentSort build() => ref.watch(settingsRepositoryProvider).sort;

  Future<void> set(DocumentSort value) {
    state = value;
    return ref.read(settingsRepositoryProvider).setSort(value);
  }
}
