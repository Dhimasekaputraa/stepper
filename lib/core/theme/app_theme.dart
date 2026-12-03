import 'package:flutter/material.dart';

/// Palet resmi dari SRS (NFR-UX02).
class AppColors {
  AppColors._();

  static const forest = Color(0xFF013F32); // utama
  static const lime = Color(0xFFE7FE25); // aksen
  static const paper = Color(0xFFFDFDFD); // latar
  static const ink = Color(0xFF161616); // teks
}

class AppTheme {
  AppTheme._();

  static const displayFont = 'DM Serif Display';
  static const bodyFont = 'Plus Jakarta Sans';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.forest,
      onPrimary: AppColors.paper,
      primaryContainer: AppColors.lime,
      onPrimaryContainer: AppColors.ink,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: bodyFont,
    );
    final t = base.textTheme;

    TextStyle? serif(TextStyle? s) => s?.copyWith(fontFamily: displayFont);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: t.copyWith(
        displayLarge: serif(t.displayLarge),
        displayMedium: serif(t.displayMedium),
        displaySmall: serif(t.displaySmall),
        headlineLarge: serif(t.headlineLarge),
        headlineMedium: serif(t.headlineMedium),
        headlineSmall: serif(t.headlineSmall),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: displayFont,
          fontSize: 26,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56), 
          padding: const EdgeInsets.symmetric(horizontal: 28),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
    );
  }
}
