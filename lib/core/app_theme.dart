import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const Color dark = Color(0xFF013F32);
  static const Color lime = Color(0xFFE7FE25);
  static const Color background = Color(0xFFFDFDFD);
  static const Color ink = Color(0xFF161616);

  static const Color primary = Color(0xFF008A66);
  static const Color primarySoft = Color(0xFF8CD1BD);
  static const Color mint = Color(0xFFB8EADC);
  static const Color mintSoft = Color(0xFFDDF0EA);
  static const Color surfaceTint = Color(0xFFF7FFFE);

  static const Color chip = Color(0xFFE8E8E8);
  static const Color field = Color(0xFFF1F1F1);
  static const Color border = Color(0xFFD9D9D9);
  static const Color muted = Color(0xFF6F6F6F);
  static const Color danger = Color(0xFFC62828);
}

class AppText {
  AppText._();

  static bool enableGoogleFonts = true;
  static TextStyle display(double size, {Color color = AppColors.ink}) {
    if (!enableGoogleFonts) {
      return TextStyle(fontSize: size, color: color, height: 1.1);
    }
    return GoogleFonts.dmSerifDisplay(
      fontSize: size,
      color: color,
      height: 1.1,
    );
  }

  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.ink,
    double? height,
  }) {
    if (!enableGoogleFonts) {
      return TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );
    }
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.background,
    ),
  );

  return base.copyWith(
    textTheme: AppText.enableGoogleFonts
        ? GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        : base.textTheme,
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.border,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColors.primary,
      inactiveTrackColor: AppColors.border,
      thumbColor: AppColors.dark,
      overlayColor: AppColors.primary.withValues(alpha: 0.12),
      trackHeight: 6,
    ),
  );
}
