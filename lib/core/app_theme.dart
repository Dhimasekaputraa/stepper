import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Warna yang sama di tema terang maupun gelap. Warna yang berubah menurut
/// tema ada di [AppPalette] dan dibaca lewat `context.colors`.
class AppColors {
  AppColors._();

  static const Color lime = Color(0xFFE7FE25);
}

/// Palet warna aplikasi. Dua instance siap pakai: [lightMode] dan [darkMode].
/// Dipasang sebagai ThemeExtension, jadi widget yang membacanya lewat
/// `context.colors` otomatis dibangun ulang saat tema berganti.
///
/// Aturan pakai lime: [primary] hanya untuk ISI (tombol, switch, snackbar)
/// dengan teks [onPrimary]. Untuk teks, ikon, garis, atau grafik di atas
/// background gunakan [accent], karena lime tidak terbaca di atas putih.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceTint,
    required this.ink,
    required this.muted,
    required this.dark,
    required this.outline,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.primarySoft,
    required this.mint,
    required this.mintSoft,
    required this.chip,
    required this.field,
    required this.border,
    required this.navInactive,
    required this.bubbleUser,
    required this.danger,
    required this.dangerSoft,
    required this.onDanger,
  });

  /// Latar layar.
  final Color background;
  /// Kartu, bottom sheet, bilah navigasi, kolom input.
  final Color surface;
  /// Kartu berlatar abu lembut.
  final Color surfaceTint;
  /// Teks utama.
  final Color ink;
  /// Teks sekunder.
  final Color muted;
  /// Teks/ikon kuat di atas mint dan kartu.
  final Color dark;
  /// Garis tepi tegas kartu dan navigasi (hitam kehijauan di mode terang).
  final Color outline;
  /// Lime: HANYA untuk isi (tombol, switch, snackbar). Jangan dipakai sebagai warna teks.
  final Color primary;
  /// Teks/ikon di atas primary (hitam).
  final Color onPrimary;
  /// Warna aksen yang terbaca di atas background: teks, ikon, garis, cincin, grafik.
  final Color accent;
  /// Trek cincin langkah.
  final Color primarySoft;
  /// Latar pil aktif, gelembung Stevi.
  final Color mint;
  /// Latar mint lembut.
  final Color mintSoft;
  /// Latar pilihan tidak aktif.
  final Color chip;
  /// Latar kolom isian.
  final Color field;
  /// Garis tepi halus.
  final Color border;
  /// Ikon tidak aktif.
  final Color navInactive;
  /// Gelembung chat pengguna.
  final Color bubbleUser;
  /// Kesalahan/hapus.
  final Color danger;
  /// Latar banner kesalahan.
  final Color dangerSoft;
  /// Teks/ikon di atas danger.
  final Color onDanger;

  static const AppPalette lightMode = AppPalette(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceTint: Color(0xFFF0FBF3),
    ink: Color(0xFF0B1F14),
    muted: Color(0xFF55695C),
    dark: Color(0xFF04381C),
    outline: Color(0xFF0B1F14),
    primary: Color(0xFF22E05E),
    onPrimary: Color(0xFF0B1F14),
    accent: Color(0xFF008A3E),
    primarySoft: Color(0xFFC8F3D6),
    mint: Color(0xFFA6F3C0),
    mintSoft: Color(0xFFDDFBE7),
    chip: Color(0xFFE6F2EA),
    field: Color(0xFFEDF5F0),
    border: Color(0xFFCFE3D6),
    navInactive: Color(0xFF6F8577),
    bubbleUser: Color(0xFFE3ECE6),
    danger: Color(0xFFC62828),
    dangerSoft: Color(0xFFFDECEA),
    onDanger: Color(0xFFFFFFFF),
  );

  static const AppPalette darkMode = AppPalette(
    background: Color(0xFF08110C),
    surface: Color(0xFF0F1C15),
    surfaceTint: Color(0xFF142A1E),
    ink: Color(0xFFF1FFF5),
    muted: Color(0xFF8CA797),
    dark: Color(0xFFB8FFD0),
    outline: Color(0xFF2F5A40),
    primary: Color(0xFF3DF27A),
    onPrimary: Color(0xFF04180C),
    accent: Color(0xFF3DF27A),
    primarySoft: Color(0xFF1F4A31),
    mint: Color(0xFF14452B),
    mintSoft: Color(0xFF10301F),
    chip: Color(0xFF1B3225),
    field: Color(0xFF14261C),
    border: Color(0xFF244233),
    navInactive: Color(0xFF7FA08D),
    bubbleUser: Color(0xFF1E3A2A),
    danger: Color(0xFFFF8A80),
    dangerSoft: Color(0xFF3A1D1F),
    onDanger: Color(0xFF2B0B0B),
  );

  static AppPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? darkMode : lightMode;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceTint,
    Color? ink,
    Color? muted,
    Color? dark,
    Color? outline,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? primarySoft,
    Color? mint,
    Color? mintSoft,
    Color? chip,
    Color? field,
    Color? border,
    Color? navInactive,
    Color? bubbleUser,
    Color? danger,
    Color? dangerSoft,
    Color? onDanger,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceTint: surfaceTint ?? this.surfaceTint,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      dark: dark ?? this.dark,
      outline: outline ?? this.outline,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      primarySoft: primarySoft ?? this.primarySoft,
      mint: mint ?? this.mint,
      mintSoft: mintSoft ?? this.mintSoft,
      chip: chip ?? this.chip,
      field: field ?? this.field,
      border: border ?? this.border,
      navInactive: navInactive ?? this.navInactive,
      bubbleUser: bubbleUser ?? this.bubbleUser,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      onDanger: onDanger ?? this.onDanger,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceTint: Color.lerp(surfaceTint, other.surfaceTint, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      dark: Color.lerp(dark, other.dark, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      mintSoft: Color.lerp(mintSoft, other.mintSoft, t)!,
      chip: Color.lerp(chip, other.chip, t)!,
      field: Color.lerp(field, other.field, t)!,
      border: Color.lerp(border, other.border, t)!,
      navInactive: Color.lerp(navInactive, other.navInactive, t)!,
      bubbleUser: Color.lerp(bubbleUser, other.bubbleUser, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  /// Palet warna sesuai tema yang sedang aktif.
  AppPalette get colors {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ?? AppPalette.of(theme.brightness);
  }
}

class AppText {
  AppText._();

  static bool enableGoogleFonts = true;

  /// [color] null berarti warna diwarisi dari tema (teks utama = `ink`).
  static TextStyle display(double size, {Color? color}) {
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
    Color? color,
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

ThemeData buildAppTheme([Brightness brightness = Brightness.light]) {
  final p = AppPalette.of(brightness);
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: p.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppPalette.lightMode.accent,
      brightness: brightness,
      // Widget bawaan Material (tombol teks, time picker, progress) memakai
      // colorScheme.primary sebagai warna teks/ikon, jadi isinya accent,
      // bukan lime.
      primary: p.accent,
      onPrimary: brightness == Brightness.light ? Colors.white : p.onPrimary,
      surface: p.background,
      onSurface: p.ink,
      error: p.danger,
      onError: p.onDanger,
    ),
  );

  final text = base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink);

  return base.copyWith(
    extensions: <ThemeExtension<dynamic>>[p],
    iconTheme: IconThemeData(color: p.ink),
    textTheme: AppText.enableGoogleFonts
        ? GoogleFonts.plusJakartaSansTextTheme(text)
        : text,
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: p.surface),
    popupMenuTheme: PopupMenuThemeData(color: p.surface),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? p.onPrimary
            : Colors.white,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? p.primary : p.border,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: p.accent,
      inactiveTrackColor: p.border,
      thumbColor: p.dark,
      overlayColor: p.accent.withValues(alpha: 0.12),
      trackHeight: 6,
    ),
  );
}