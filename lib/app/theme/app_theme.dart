import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const seed = Color(0xFFAF8BFF);
  static const surface = Color(0xFF1B1726);
  static const background = Color(0xFF080313);

  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      primaryColor: seed,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      ).copyWith(primary: seed, surface: surface),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
      ),
    );
  }
}
