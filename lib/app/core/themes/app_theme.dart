import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// ThemeData light (Catppuccin Latte) dan dark (Catppuccin Mocha).
abstract final class AppTheme {
  static final ThemeData light = _build(
    CatppuccinPalette.latte,
    Brightness.light,
  );

  static final ThemeData dark = _build(
    CatppuccinPalette.mocha,
    Brightness.dark,
  );

  static ThemeData _build(CatppuccinPalette p, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = _scheme(p, brightness);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.base,
      canvasColor: p.base,
      appBarTheme: AppBarTheme(
        backgroundColor: p.base,
        foregroundColor: p.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: p.mantle,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.surface0),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.surface0, thickness: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.mantle,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.surface2,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.mantle,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.surface1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.surface1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.blue, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.mantle,
        selectedColor: p.surface1,
        side: BorderSide(color: p.surface1),
        labelStyle: TextStyle(color: p.text),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.surface0,
        contentTextStyle: TextStyle(color: p.text),
        actionTextColor: p.blue,
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: p.text,
        displayColor: p.text,
      ),
      extensions: [AppColors.fromPalette(p, dark: isDark)],
    );
  }

  static ColorScheme _scheme(CatppuccinPalette p, Brightness brightness) {
    // Teks di atas warna aksen: gelap di Mocha (aksen pastel), terang di Latte.
    final onAccent = brightness == Brightness.dark ? p.crust : p.base;

    return ColorScheme(
      brightness: brightness,
      primary: p.blue,
      onPrimary: onAccent,
      primaryContainer: p.surface0,
      onPrimaryContainer: p.blue,
      secondary: p.mauve,
      onSecondary: onAccent,
      secondaryContainer: p.surface0,
      onSecondaryContainer: p.mauve,
      tertiary: p.teal,
      onTertiary: onAccent,
      tertiaryContainer: p.surface0,
      onTertiaryContainer: p.teal,
      error: p.red,
      onError: onAccent,
      surface: p.base,
      onSurface: p.text,
      onSurfaceVariant: p.subtext0,
      surfaceContainerLowest: p.crust,
      surfaceContainerLow: p.mantle,
      surfaceContainer: p.surface0,
      surfaceContainerHigh: p.surface1,
      surfaceContainerHighest: p.surface2,
      outline: p.overlay0,
      outlineVariant: p.surface1,
      inverseSurface: p.text,
      onInverseSurface: p.base,
      inversePrimary: p.lavender,
      shadow: p.crust,
      scrim: p.crust,
      surfaceTint: Colors.transparent,
    );
  }
}
