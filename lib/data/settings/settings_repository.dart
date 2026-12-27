import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ThemePreference { system, light, dark }

/// Simple preferences. Documents and reading positions belong in the database.
class SettingsRepository {
  SettingsRepository(this._preferences);

  static const _themeKey = 'theme';
  static const keys = {_themeKey};

  final SharedPreferencesWithCache _preferences;

  ThemePreference get theme =>
      ThemePreference.values.asNameMap()[_preferences.getString(_themeKey)] ??
      ThemePreference.system;

  Future<void> setTheme(ThemePreference value) =>
      _preferences.setString(_themeKey, value.name);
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
