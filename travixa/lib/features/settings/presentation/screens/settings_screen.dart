import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/services/local_storage_service.dart';

/// Persists the user's theme choice via [LocalStorageService] and exposes
/// it as a [ThemeMode] so `MaterialApp.router` can react immediately.
final themeModeProvider = StateNotifierProvider<ThemeModeController, ThemeMode>((ref) => ThemeModeController());

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController() : super(_load());

  static ThemeMode _load() {
    final stored = sl<LocalStorageService>().getSetting<String>(AppConstants.keyThemeMode, defaultValue: 'dark');
    return switch (stored) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  void update(ThemeMode mode) {
    state = mode;
    sl<LocalStorageService>().setSetting(AppConstants.keyThemeMode, mode.name);
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
              ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.settings_suggest_outlined), label: Text('Auto')),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) => ref.read(themeModeProvider.notifier).update(selection.first),
          ),
          const SizedBox(height: 28),
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const ListTile(contentPadding: EdgeInsets.zero, title: Text('Version'), trailing: Text('1.0.0')),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Terms of Service'), onTap: () {}),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Privacy Policy'), onTap: () {}),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Support'), onTap: () {}),
        ],
      ),
    );
  }
}
