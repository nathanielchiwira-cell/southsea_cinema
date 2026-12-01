import 'package:southsea_cinema/constants.dart';
import 'package:flutter/material.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/repositories/settings_repository.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  runApp(const SouthseaCinemaApp());
}

class SouthseaCinemaApp extends StatefulWidget {
  const SouthseaCinemaApp({
    super.key,
    this.settingsRepository,
  });

  final SettingsRepository? settingsRepository;

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  late final SettingsRepository _settingsRepository;
  ThemeMode _themeMode = ThemeMode.dark;
  bool _themeModeWasUpdated = false;

  @override
  void initState() {
    super.initState();
    _settingsRepository = widget.settingsRepository ?? SettingsRepository();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final ThemeMode savedThemeMode = await _settingsRepository.loadThemeMode();

    if (!mounted || _themeModeWasUpdated) {
      return;
    }

    setState(() {
      _themeMode = savedThemeMode;
    });
  }

  Future<void> _updateThemeMode(ThemeMode themeMode) async {
    await _settingsRepository.saveThemeMode(themeMode);

    if (!mounted) {
      return;
    }

    _themeModeWasUpdated = true;
    setState(() {
      _themeMode = themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: _themeMode,
      initialRoute: '/',
      routes: <String, WidgetBuilder>{
        '/': (BuildContext context) {
          return const HomeView();
        },
        '/basket': (BuildContext context) {
          return const BasketView();
        },
        '/settings': (BuildContext context) {
          return SettingsView(
            themeMode: _themeMode,
            onThemeModeChanged: _updateThemeMode,
          );
        },
      },
    );
  }
}

ThemeData _buildDarkTheme() {
  return ThemeData.dark().copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: cinemaSurface,
      iconTheme: IconThemeData(color: cinemaBrand),
      titleTextStyle: cinemaHeaderStyle,
      elevation: 0,
    ),
    scaffoldBackgroundColor: cinemaBackground,
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: cinemaBrand,
      primary: cinemaBrand,
      surface: cinemaSurface,
    ),
  );
}

ThemeData _buildLightTheme() {
  return ThemeData.light().copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: cinemaSurfaceLight,
      iconTheme: const IconThemeData(color: cinemaFontDark),
      titleTextStyle: cinemaHeaderStyle.copyWith(color: cinemaFontDark),
      elevation: 0,
    ),
    scaffoldBackgroundColor: cinemaBackgroundLight,
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.light,
      seedColor: cinemaBrand,
      primary: cinemaBrand,
      surface: cinemaSurfaceLight,
    ),
  );
}
