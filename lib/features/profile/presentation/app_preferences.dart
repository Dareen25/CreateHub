import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences._();

  static final AppPreferences instance = AppPreferences._();

  static const _themeKey = 'app_theme_mode';
  static const _localeKey = 'app_locale_code';

  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);
  final ValueNotifier<Locale?> locale = ValueNotifier(null);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);
      if (savedTheme != null) {
        themeMode.value = switch (savedTheme) {
          'dark' => ThemeMode.dark,
          'system' => ThemeMode.system,
          _ => ThemeMode.light,
        };
      }
      final savedLocale = prefs.getString(_localeKey);
      if (savedLocale != null && savedLocale.isNotEmpty) {
        locale.value = Locale(savedLocale);
      }
    } catch (_) {
      // Keep default theme and system locale if preferences fail to load.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = switch (mode) {
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
      };
      await prefs.setString(_themeKey, value);
    } catch (_) {}
  }

  Future<void> setLocale(Locale? nextLocale) async {
    locale.value = nextLocale;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (nextLocale == null) {
        await prefs.remove(_localeKey);
      } else {
        await prefs.setString(_localeKey, nextLocale.languageCode);
      }
    } catch (_) {}
  }
}
