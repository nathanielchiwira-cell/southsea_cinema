import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/repositories/settings_repository.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

base class FailingPreferencesStore extends InMemorySharedPreferencesAsync {
  FailingPreferencesStore()
      : super.withData(<String, Object>{'themeMode': 'dark'});

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    throw Exception('simulated preference write failure');
  }
}

Future<void> openSettingsView(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('My Settings'));
  await tester.pumpAndSettle();
}

void expectReadableContrast(Color foreground, Color background, double ratio) {
  final double foregroundLuminance = foreground.computeLuminance();
  final double backgroundLuminance = background.computeLuminance();
  final double lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final double darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;

  expect((lighter + 0.05) / (darker + 0.05), greaterThanOrEqualTo(ratio));
}

Future<void> expectReadableThemeColors(WidgetTester tester) async {
  final ThemeData theme = Theme.of(tester.element(find.byType(HomeView)));
  final ColorScheme colorScheme = theme.colorScheme;

  expect(theme.appBarTheme.backgroundColor, colorScheme.surface);
  expect(
    theme.appBarTheme.iconTheme?.color,
    theme.brightness == Brightness.dark ? cinemaBrand : cinemaFontDark,
  );
  expect(
    tester.widget<Card>(find.byType(Card).first).color,
    colorScheme.surface,
  );

  final TextStyle appBarTitleStyle = theme.appBarTheme.titleTextStyle!;
  expectReadableContrast(
    appBarTitleStyle.color!,
    theme.appBarTheme.backgroundColor!,
    4.5,
  );

  final ElevatedButton button =
      tester.widget<ElevatedButton>(find.byType(ElevatedButton).first);
  final ButtonStyle buttonStyle = button.style!;
  final Color buttonBackground =
      buttonStyle.backgroundColor!.resolve(const <WidgetState>{})!;
  final Color buttonForeground =
      buttonStyle.foregroundColor!.resolve(const <WidgetState>{})!;
  expect(buttonBackground, colorScheme.primary);
  expectReadableContrast(buttonForeground, buttonBackground, 4.5);

  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();

  final Drawer drawer = tester.widget<Drawer>(find.byType(Drawer));
  expect(drawer.backgroundColor, theme.scaffoldBackgroundColor);
  final Finder drawerHeader = find.descendant(
    of: find.byType(Drawer),
    matching: find.byWidgetPredicate(
      (Widget widget) =>
          widget is Container && widget.color == colorScheme.surface,
    ),
  );
  expect(drawerHeader, findsOneWidget);

  final Icon closeIcon = tester.widget<Icon>(
    find.descendant(
      of: find.byType(Drawer),
      matching: find.byIcon(Icons.close),
    ),
  );
  expect(closeIcon.color, theme.appBarTheme.iconTheme?.color);
  expectReadableContrast(
    closeIcon.color!,
    colorScheme.surface,
    3,
  );

  final Color homeLabelColor = DefaultTextStyle.of(
    tester.element(find.text('Home')),
  ).style.color!;
  expectReadableContrast(homeLabelColor, drawer.backgroundColor!, 4.5);

  await tester.tap(find.byIcon(Icons.close));
  await tester.pumpAndSettle();
}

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
    await expectReadableThemeColors(tester);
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
    expect(
      Theme.of(tester.element(find.byType(HomeView))).brightness,
      Brightness.light,
    );
    await expectReadableThemeColors(tester);

    await openSettingsView(tester);

    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
  });

  testWidgets('switch updates and saves the theme mode',
      (WidgetTester tester) async {
    final SettingsRepository repository =
        SettingsRepository(preferences: preferences);

    await tester.pumpWidget(
      SouthseaCinemaApp(settingsRepository: repository),
    );
    await tester.pumpAndSettle();
    await openSettingsView(tester);

    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    final SettingsView updatedSettingsView =
        tester.widget<SettingsView>(find.byType(SettingsView));
    final SwitchListTile switchTile =
        tester.widget<SwitchListTile>(find.byType(SwitchListTile));

    expect(app.themeMode, ThemeMode.light);
    expect(
      Theme.of(tester.element(find.byType(SettingsView))).brightness,
      Brightness.light,
    );
    expect(updatedSettingsView.themeMode, ThemeMode.light);
    expect(switchTile.value, isFalse);
    expect(await repository.loadThemeMode(), ThemeMode.light);
  });

  testWidgets('shows feedback and keeps the theme when saving fails',
      (WidgetTester tester) async {
    SharedPreferencesAsyncPlatform.instance = FailingPreferencesStore();
    final SettingsRepository repository =
        SettingsRepository(preferences: SharedPreferencesAsync());

    await tester.pumpWidget(
      SouthseaCinemaApp(settingsRepository: repository),
    );
    await tester.pumpAndSettle();
    await openSettingsView(tester);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(find.textContaining('Could not save your theme preference'),
        findsOneWidget);
    expect(app.themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(SettingsView)))
          .scaffoldBackgroundColor,
      cinemaBackground,
    );
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    expect(await repository.loadThemeMode(), ThemeMode.dark);
  });
}
