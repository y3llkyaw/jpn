import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// ─── Nekogo Design System ────────────────────────────────────────────────────
///
/// Minimalist monochrome palette — color is used only where it earns its place.
///
/// Light surfaces:
///   bg       #F5F5F3  warm off-white scaffold
///   card     #FFFFFF  cards, app bar
///   muted    #EFEFED  chips, dividers, subtle fills
///
/// Text:
///   ink      #1A1A1A  primary text
///   sub      #737373  secondary / labels
///   hint     #B8B8B8  placeholder / disabled
///
/// Accent (used ONLY for primary interactive elements):
///   accent   #2C5282  deep navy-blue — restrained, calm
///
/// Everything else — icons, chips, borders — stays gray.
/// ─────────────────────────────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  // ── Light palette ─────────────────────────────────────────────────────────
  static const _bg     = Color(0xFFF5F5F3);
  static const _card   = Color(0xFFFFFFFF);
  static const _muted  = Color(0xFFEFEFED);
  static const _border = Color(0xFFE2E2E0);

  static const _ink  = Color(0xFF1A1A1A);
  static const _sub  = Color(0xFF737373);
  static const _hint = Color(0xFFB8B8B8);

  // Single accent. Used for: progress bars, active tabs, primary buttons, links.
  static const _accent     = Color(0xFF2C5282);
  static const _accentFill = Color(0xFFEBF0F8); // very desaturated for containers

  // ── Dark palette ──────────────────────────────────────────────────────────
  static const _bgDark    = Color(0xFF141414);
  static const _cardDark  = Color(0xFF1E1E1E);
  static const _mutedDark = Color(0xFF2A2A2A);
  static const _borderDark = Color(0xFF323232);

  static const _inkDark  = Color(0xFFE8E8E6);
  static const _subDark  = Color(0xFF8A8A8A);
  static const _hintDark = Color(0xFF555555);

  static const _accentDark     = Color(0xFF7BA7D4);
  static const _accentFillDark = Color(0xFF1A2A3A);

  // ── Semantic colors (quiz only, NOT in the ColorScheme) ───────────────────
  static const srsAgain = Color(0xFF737373); // neutral gray
  static const srsHard  = Color(0xFFC08040); // warm amber — minimal
  static const srsGood  = Color(0xFF3D7A5A); // forest green — minimal
  static const srsEasy  = Color(0xFF2C5282); // same as accent

  // ── Light ColorScheme ─────────────────────────────────────────────────────
  static const _light = ColorScheme(
    brightness: Brightness.light,
    // Only one accent
    primary:            _accent,
    onPrimary:          _card,
    primaryContainer:   _accentFill,
    onPrimaryContainer: _accent,
    // Secondary = gray (no second accent color)
    secondary:            _sub,
    onSecondary:          _card,
    secondaryContainer:   _muted,
    onSecondaryContainer: _ink,
    // Tertiary = hint gray
    tertiary:            _hint,
    onTertiary:          _card,
    tertiaryContainer:   _muted,
    onTertiaryContainer: _sub,
    // Error — red but calm
    error:            Color(0xFFB94040),
    onError:          _card,
    errorContainer:   Color(0xFFFFECEC),
    onErrorContainer: Color(0xFF6B0000),
    // Surfaces — all shades of white/off-white
    surface:                    _card,
    onSurface:                  _ink,
    onSurfaceVariant:           _sub,
    outline:                    _hint,
    outlineVariant:             _border,
    surfaceDim:              _muted,
    surfaceBright:           _card,
    surfaceContainerLowest:  _card,
    surfaceContainerLow:     _bg,
    surfaceContainer:        _muted,
    surfaceContainerHigh:    Color(0xFFE8E8E6),
    surfaceContainerHighest: Color(0xFFE0E0DE),
    shadow:         Color(0x00000000), // no shadows
    scrim:          Color(0xFF000000),
    inverseSurface:  _ink,
    inversePrimary:  _accentFill,
  );

  // ── Dark ColorScheme ──────────────────────────────────────────────────────
  static const _dark = ColorScheme(
    brightness: Brightness.dark,
    primary:            _accentDark,
    onPrimary:          _bgDark,
    primaryContainer:   _accentFillDark,
    onPrimaryContainer: _accentDark,
    secondary:            _subDark,
    onSecondary:          _bgDark,
    secondaryContainer:   _mutedDark,
    onSecondaryContainer: _inkDark,
    tertiary:            _hintDark,
    onTertiary:          _bgDark,
    tertiaryContainer:   _mutedDark,
    onTertiaryContainer: _subDark,
    error:            Color(0xFFE88080),
    onError:          Color(0xFF3A0000),
    errorContainer:   Color(0xFF5C0000),
    onErrorContainer: Color(0xFFFFCCCC),
    surface:                    _cardDark,
    onSurface:                  _inkDark,
    onSurfaceVariant:           _subDark,
    outline:                    _hintDark,
    outlineVariant:             _borderDark,
    surfaceDim:              _bgDark,
    surfaceBright:           Color(0xFF2A2A2A),
    surfaceContainerLowest:  Color(0xFF0E0E0E),
    surfaceContainerLow:     _bgDark,
    surfaceContainer:        _cardDark,
    surfaceContainerHigh:    _mutedDark,
    surfaceContainerHighest: Color(0xFF303030),
    shadow:         Color(0x00000000),
    scrim:          Color(0xFF000000),
    inverseSurface:  _inkDark,
    inversePrimary:  _accentFillDark,
  );

  // ── ThemeData builder ─────────────────────────────────────────────────────
  static ThemeData _build(ColorScheme cs) {
    final isDark = cs.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: isDark ? _bgDark : _bg,
      fontFamily: 'Inter',

      // ── App bar — clean, no border ────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor:        isDark ? _cardDark : _card,
        foregroundColor:        cs.onSurface,
        elevation:              0,
        scrolledUnderElevation: 0,
        centerTitle:            false,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color:       cs.onSurface,
          fontSize:    17,
          fontWeight:  FontWeight.w700,
          fontFamily:  'Inter',
          letterSpacing: 0.1,
        ),
        iconTheme: IconThemeData(color: cs.onSurface, size: 22),
      ),

      // ── Cards — white, 16-radius, hairline border, zero elevation ─────────
      cardTheme: CardThemeData(
        color:     isDark ? _cardDark : _card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? _borderDark : _border,
            width: 1,
          ),
        ),
        margin: EdgeInsets.zero,
      ),

      // ── Buttons ───────────────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          elevation:       0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize:   15,
            fontWeight: FontWeight.w700,
            fontFamily: 'Inter',
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize:   15,
            fontWeight: FontWeight.w700,
            fontFamily: 'Inter',
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.onSurface,
          side: BorderSide(color: cs.outlineVariant, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize:   15,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          textStyle: const TextStyle(
            fontSize:   14,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
        ),
      ),

      // ── Chips — plain gray, no colors ─────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? _mutedDark : _muted,
        labelStyle: TextStyle(
          color:      cs.onSurface,
          fontSize:   12,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),

      // ── Input — filled, no border until focused ───────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled:    true,
        fillColor: isDark ? _mutedDark : _muted,
        hintStyle: TextStyle(
          color:      cs.outline,
          fontFamily: 'Inter',
          fontSize:   15,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical:   16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
      ),

      // ── List tile ─────────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        tileColor: isDark ? _cardDark : _card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical:   8,
        ),
        iconColor: cs.outline,
      ),

      // ── Divider ───────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color:     isDark ? _borderDark : _border,
        thickness: 1,
        space:     1,
      ),

      // ── Progress — accent only ────────────────────────────────────────────
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color:              cs.primary,
        linearTrackColor:   isDark ? _mutedDark : _muted,
        circularTrackColor: isDark ? _mutedDark : _muted,
        linearMinHeight:    3,
      ),

      // ── Bottom nav — gray unless selected ────────────────────────────────
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor:     isDark ? _cardDark : _card,
        selectedItemColor:   cs.primary,
        unselectedItemColor: cs.onSurfaceVariant,
        type:                BottomNavigationBarType.fixed,
        elevation:           0,
        selectedLabelStyle:  const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize:   12,
          fontFamily: 'Inter',
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize:   12,
          fontFamily: 'Inter',
        ),
      ),

      // ── FAB ───────────────────────────────────────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        elevation:       0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),

      // ── Snack bar ─────────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        behavior:        SnackBarBehavior.floating,
        backgroundColor: isDark ? _mutedDark : _ink,
        contentTextStyle: TextStyle(
          color:      isDark ? _inkDark : _card,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
          fontSize:   14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
      ),

      // ── Dialog ───────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? _cardDark : _card,
        elevation:       0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        titleTextStyle: TextStyle(
          color:      cs.onSurface,
          fontSize:   18,
          fontWeight: FontWeight.w700,
          fontFamily: 'Inter',
        ),
        contentTextStyle: TextStyle(
          color:      cs.onSurfaceVariant,
          fontSize:   14,
          fontFamily: 'Inter',
          height:     1.5,
        ),
      ),

      // ── Bottom sheet ──────────────────────────────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? _cardDark : _card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        elevation: 0,
      ),

      // ── Icon ─────────────────────────────────────────────────────────────
      iconTheme: IconThemeData(color: cs.outline, size: 22),

      // ── Typography ────────────────────────────────────────────────────────
      textTheme: const TextTheme(
        displayLarge:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w800),
        displayMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w800),
        displaySmall:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700),
        headlineLarge:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700),
        headlineMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700),
        headlineSmall:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
        titleLarge:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, fontSize: 18),
        titleMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 16),
        titleSmall:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 14),
        bodyLarge:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w400, fontSize: 16, height: 1.6),
        bodyMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w400, fontSize: 14, height: 1.5),
        bodySmall:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w400, fontSize: 13, height: 1.4),
        labelLarge:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, fontSize: 14),
        labelMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 12),
        labelSmall:  TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 11, letterSpacing: 0.5),
      ),
    );
  }

  static ThemeData get light => _build(_light);
  static ThemeData get dark  => _build(_dark);
}
