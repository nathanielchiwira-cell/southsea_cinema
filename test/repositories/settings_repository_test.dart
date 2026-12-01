import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/repositories/settings_repository.dart';

void main() {
  late SharedPreferencesAsyncPlatform? originalPlatform;

  setUp(() {
    originalPlatform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() {
    SharedPreferencesAsyncPlatform.instance = originalPlatform;
  });

  group('SettingsRepository', () {
    test('defaults to dark mode when no preference has been saved', () async {
      final SettingsRepository repository = SettingsRepository();

      expect(await repository.loadThemeMode(), ThemeMode.dark);
    });

    test('saves and loads the selected theme mode', () async {
      final SettingsRepository repository = SettingsRepository();

      await repository.saveThemeMode(ThemeMode.light);

      expect(await repository.loadThemeMode(), ThemeMode.light);
    });

    test('defaults to dark mode for an unrecognized saved value', () async {
      final SharedPreferencesAsync preferences = SharedPreferencesAsync();
      await preferences.setString('themeMode', 'unexpected');
      final SettingsRepository repository =
          SettingsRepository(preferences: preferences);

      expect(await repository.loadThemeMode(), ThemeMode.dark);
    });
  });
}
