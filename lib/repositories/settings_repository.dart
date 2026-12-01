import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  SettingsRepository({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _themeModeKey = 'themeMode';

  final SharedPreferencesAsync _preferences;

  Future<ThemeMode> loadThemeMode() async {
    final String? storedMode = await _preferences.getString(_themeModeKey);

    return switch (storedMode) {
      'system' => ThemeMode.system,
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.dark,
    };
  }

  Future<void> saveThemeMode(ThemeMode themeMode) {
    return _preferences.setString(_themeModeKey, themeMode.name);
  }
}
