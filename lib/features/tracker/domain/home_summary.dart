import '../../../core/format.dart';
import 'estimates.dart';

/// Template lokal kartu "Ringkasan" (BR-31): tanpa Gemini, tanpa internet.
String buildHomeSummary({
  required int steps,
  required double km,
  required int kcal,
  required int weeklyAverage,
}) {
  return 'Kamu hari ini berhasil mencapai ${formatThousands(steps)} langkah '
      'dengan jarak ${formatKm(km)} km dan kamu sudah membakar kalori sebesar '
      '$kcal kkal. Rata-rata langkah minggu ini adalah '
      '${formatThousands(weeklyAverage)}. Konsultasikan kepada Stevi untuk '
      'mendapatkan rekomendasi.';
}
