import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode themeMode) onThemeModeChanged;

  Future<void> _changeThemeMode(
    BuildContext context,
    bool darkModeEnabled,
  ) async {
    final ThemeMode selectedMode =
        darkModeEnabled ? ThemeMode.dark : ThemeMode.light;

    try {
      await onThemeModeChanged(selectedMode);
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save your theme preference: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(appTitle)),
      drawer: const NavDrawer(),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('My Settings'),
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            subtitle: const Text('Use the dark colour scheme'),
            value: themeMode == ThemeMode.dark,
            onChanged: (bool darkModeEnabled) {
              _changeThemeMode(context, darkModeEnabled);
            },
          ),
        ],
      ),
    );
  }
}
