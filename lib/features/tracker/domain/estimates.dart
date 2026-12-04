import '../../profile/domain/profile.dart';

// Konstanta di satu tempat agar mudah dikalibrasi (BR-12).
const double maleStrideFactor = 0.415;
const double femaleStrideFactor = 0.413;
const double kcalPerKmPerKg = 1.0;

/// Panjang langkah (cm) = tinggi x faktor (BR-11).
double strideLengthCm({required double heightCm, required Gender gender}) =>
    heightCm * (gender == Gender.male ? maleStrideFactor : femaleStrideFactor);

/// Jarak (km), belum dibulatkan (BR-11). Selalu ditampilkan sebagai "perkiraan".
double distanceKm({
  required int steps,
  required double heightCm,
  required Gender gender,
}) =>
    steps * strideLengthCm(heightCm: heightCm, gender: gender) / 100000;

/// Kalori (kkal) dihitung dari jarak yang belum dibulatkan (BR-12).
int caloriesKcal({
  required int steps,
  required double heightCm,
  required double weightKg,
  required Gender gender,
}) =>
    (distanceKm(steps: steps, heightCm: heightCm, gender: gender) *
            weightKg *
            kcalPerKmPerKg)
        .round();

/// 1 desimal dengan koma, mis. 6,4.
String formatKm(double km) => km.toStringAsFixed(1).replaceAll('.', ',');
