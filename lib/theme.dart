import 'package:flutter/material.dart';

class AppTheme {
  // 1. Define your core brand colors
  static const Color _lightPrimary = Color(0xFF3F51B5); // Indigo
  static const Color _lightSecondary = Color(0xFFFF9800); // Orange
  static const Color _lightBackground = Color(0xFFF8F9FA);

  static const Color _darkPrimary = Color(0xFFC5CAE9);
  static const Color _darkSecondary = Color(0xFFFFB74D);
  static const Color _darkBackground = Color(0xFF121212);

  // 2. Light Theme Data
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _lightPrimary,
      primary: _lightPrimary,
      secondary: _lightSecondary,
      surface: _lightBackground,
      brightness: Brightness.light,
    ),
    textTheme: _textTheme,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );

  // 3. Dark Theme Data
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _darkPrimary,
      primary: _darkPrimary,
      secondary: _darkSecondary,
      surface: _darkBackground,
      brightness: Brightness.dark,
    ),
    textTheme: _textTheme,
    appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
    cardTheme: CardThemeData(
      elevation: 0,
      color: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  // 4. Shared Typography
  static const TextTheme _textTheme = TextTheme(
    displayMedium: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
    ),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16, letterSpacing: 0.15),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
  );
}
