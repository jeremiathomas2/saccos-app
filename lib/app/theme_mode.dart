import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/secure_storage.dart';

const _kThemeModeKey = 'app_theme_mode';

/// Light / dark / system theme preference, persisted across launches.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

/// Call once at startup to restore the saved preference.
Future<void> loadThemeMode(WidgetRef ref) async {
  final storage = ref.read(secureStorageProvider);
  final saved = await storage.read(key: _kThemeModeKey);
  switch (saved) {
    case 'light':
      ref.read(themeModeProvider.notifier).state = ThemeMode.light;
    case 'dark':
      ref.read(themeModeProvider.notifier).state = ThemeMode.dark;
    default:
      ref.read(themeModeProvider.notifier).state = ThemeMode.system;
  }
}

Future<void> setThemeMode(WidgetRef ref, ThemeMode mode) async {
  ref.read(themeModeProvider.notifier).state = mode;
  final storage = ref.read(secureStorageProvider);
  await storage.write(key: _kThemeModeKey, value: mode.name);
}
