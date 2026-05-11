import 'package:flutter/material.dart';

/// Duolingo-inspired theme for Nekogo.
///
/// Colours based on Duolingo's signature palette:
/// - Primary green (#58CC02) — correct / positive actions
/// - Secondary blue (#1CB0F6) — info / interactive elements
/// - Tertiary purple (#CE82FF) — streaks / rewards
/// - Error red (#FF4B4B) — mistakes
/// - Warning gold (#FFC800) — highlights / badges
class AppTheme {
  AppTheme._();

  // ─── Duolingo Brand Colours ──────────────────────────────────────────
  static const _duoGreen = Color(0xFF58CC02);
  static const _duoGreenDark = Color(0xFF45A301);
  static const _duoBlue = Color(0xFF1CB0F6);
  static const _duoPurple = Color(0xFFCE82FF);
  static const _duoRed = Color(0xFFFF4B4B);

  // ─── Light Scheme ────────────────────────────────────────────────────
  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    // Green primary
    primary: _duoGreen,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFD7F5C2),
    onPrimaryContainer: Color(0xFF1B5E00),
    // Blue secondary
    secondary: _duoBlue,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFD0EEFF),
    onSecondaryContainer: Color(0xFF004C6D),
    // Purple tertiary
    tertiary: _duoPurple,
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFF2DAFF),
    onTertiaryContainer: Color(0xFF4A0072),
    // Red error
    error: _duoRed,
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF8C0009),
    // Surfaces
    surface: Color(0xFFF7F7F7),
    onSurface: Color(0xFF1A1A1A),
    onSurfaceVariant: Color(0xFF6E6E6E),
    outline: Color(0xFFAFAFAF),
    outlineVariant: Color(0xFFE0E0E0),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2F2F2F),
    inversePrimary: Color(0xFF8EE65A),
    surfaceDim: Color(0xFFE8E8E8),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF5F5F5),
    surfaceContainer: Color(0xFFEFEFEF),
    surfaceContainerHigh: Color(0xFFE8E8E8),
    surfaceContainerHighest: Color(0xFFE0E0E0),
  );

  // ─── Dark Scheme ─────────────────────────────────────────────────────
  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    // Green primary
    primary: _duoGreen,
    onPrimary: Color(0xFF003A00),
    primaryContainer: _duoGreenDark,
    onPrimaryContainer: Color(0xFFD7F5C2),
    // Blue secondary
    secondary: _duoBlue,
    onSecondary: Color(0xFF003549),
    secondaryContainer: Color(0xFF0E7AAD),
    onSecondaryContainer: Color(0xFFD0EEFF),
    // Purple tertiary
    tertiary: _duoPurple,
    onTertiary: Color(0xFF3A0057),
    tertiaryContainer: Color(0xFF9A4FCC),
    onTertiaryContainer: Color(0xFFF2DAFF),
    // Red error
    error: Color(0xFFFF6B6B),
    onError: Color(0xFF5C0004),
    errorContainer: Color(0xFF8C0009),
    onErrorContainer: Color(0xFFFFDAD6),
    // Surfaces
    surface: Color(0xFF131F24),
    onSurface: Color(0xFFE8E8E8),
    onSurfaceVariant: Color(0xFFAFAFAF),
    outline: Color(0xFF6E6E6E),
    outlineVariant: Color(0xFF3A3A3A),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE8E8E8),
    inversePrimary: _duoGreenDark,
    surfaceDim: Color(0xFF0E171B),
    surfaceBright: Color(0xFF2A3940),
    surfaceContainerLowest: Color(0xFF0A1216),
    surfaceContainerLow: Color(0xFF151F24),
    surfaceContainer: Color(0xFF1B272D),
    surfaceContainerHigh: Color(0xFF243137),
    surfaceContainerHighest: Color(0xFF2F3D43),
  );

  // ─── Shared ThemeData builder ────────────────────────────────────────
  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,

      // Scaffold
      scaffoldBackgroundColor: colorScheme.surface,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),

      // Cards — Duolingo uses chunky, rounded cards
      cardTheme: CardThemeData(
        color: isDark
            ? colorScheme.surfaceContainerHigh
            : colorScheme.surfaceBright,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant,
            width: 2,
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      ),

      // Elevated buttons — Duo's signature "3D" buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Text buttons
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Bottom nav — clean look
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),

      // FAB
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: isDark
            ? colorScheme.surfaceContainerHighest
            : colorScheme.surfaceContainerLow,
        labelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        side: BorderSide.none,
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 2,
      ),

      // Snackbar
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? colorScheme.surfaceContainerHighest
            : colorScheme.inverseSurface,
        contentTextStyle: TextStyle(
          color: isDark
              ? colorScheme.onSurface
              : colorScheme.inversePrimary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // Progress indicator
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.outlineVariant,
        circularTrackColor: colorScheme.outlineVariant,
      ),

      // ListTile
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),

      // Icon
      iconTheme: IconThemeData(
        color: colorScheme.onSurfaceVariant,
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? colorScheme.surfaceContainerHigh
            : colorScheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),

      // Text theme — bold and friendly
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w900),
        displayMedium: TextStyle(fontWeight: FontWeight.w800),
        displaySmall: TextStyle(fontWeight: FontWeight.w800),
        headlineLarge: TextStyle(fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
        titleSmall: TextStyle(fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontWeight: FontWeight.w500),
        bodyMedium: TextStyle(fontWeight: FontWeight.w500),
        bodySmall: TextStyle(fontWeight: FontWeight.w400),
        labelLarge: TextStyle(fontWeight: FontWeight.w700),
        labelMedium: TextStyle(fontWeight: FontWeight.w600),
        labelSmall: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  /// Light theme.
  static ThemeData get light => _buildTheme(_lightScheme);

  /// Dark theme.
  static ThemeData get dark => _buildTheme(_darkScheme);
}
