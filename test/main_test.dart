import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/repositories/settings_repository.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

void main() {
  late SharedPreferencesAsyncPlatform? originalPlatform;
  late SharedPreferencesAsync preferences;

  setUp(() {
    rootBundle.clear();
    originalPlatform = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    preferences = SharedPreferencesAsync();
  });

  tearDown(() {
    SharedPreferencesAsyncPlatform.instance = originalPlatform;
  });

  testWidgets('home page displays title, movie cards and booking buttons',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      SouthseaCinemaApp(
        settingsRepository: SettingsRepository(preferences: preferences),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Southsea Cinema & Arts Centre'),
      findsOneWidget,
    );

    expect(find.byType(MovieCard), findsWidgets);

    expect(
      find.text("Marvels's Spider-Man: No Way Home (2021)"),
      findsOneWidget,
    );

    expect(
      find.text('Black Panther (2018)'),
      findsOneWidget,
    );

    expect(
      find.widgetWithText(ElevatedButton, 'Book Tickets'),
      findsWidgets,
    );
  });

  testWidgets('loads the saved theme mode', (WidgetTester tester) async {
    await preferences.setString('themeMode', 'light');

    await tester.pumpWidget(
      SouthseaCinemaApp(
        settingsRepository: SettingsRepository(preferences: preferences),
      ),
    );
    await tester.pumpAndSettle();

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(app.themeMode, ThemeMode.light);
    expect(Theme.of(tester.element(find.byType(HomeView))).brightness,
        Brightness.light);
  });

  testWidgets('updates and saves the theme mode', (WidgetTester tester) async {
    final SettingsRepository repository =
        SettingsRepository(preferences: preferences);

    await tester.pumpWidget(
      SouthseaCinemaApp(settingsRepository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Settings'));
    await tester.pumpAndSettle();

    final SettingsView settingsView =
        tester.widget<SettingsView>(find.byType(SettingsView));
    await settingsView.onThemeModeChanged(ThemeMode.light);
    await tester.pumpAndSettle();

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    final SettingsView updatedSettingsView =
        tester.widget<SettingsView>(find.byType(SettingsView));

    expect(app.themeMode, ThemeMode.light);
    expect(
      Theme.of(tester.element(find.byType(SettingsView))).brightness,
      Brightness.light,
    );
    expect(updatedSettingsView.themeMode, ThemeMode.light);
    expect(await repository.loadThemeMode(), ThemeMode.light);
  });
}
