import 'package:flutter/material.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(seedColor: const Color(0xFF1C1C1E)).copyWith(
      primary: const Color(0xFF1C1C1E),
      onPrimary: Colors.white,
      surface: const Color(0xFFFAF8F4),
    ),
    scaffoldBackgroundColor: const Color(0xFFFAF8F4),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFB2D8D4),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFB2D8D4),
      onPrimary: const Color(0xFF1C1C1E),
      surface: const Color(0xFF1C1C1E),
    ),
    scaffoldBackgroundColor: const Color(0xFF1C1C1E),
  );
}