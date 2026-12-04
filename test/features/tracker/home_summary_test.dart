import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/features/tracker/domain/home_summary.dart';

void main() {
  test('template ringkasan sesuai BR-31', () {
    final s = buildHomeSummary(
      steps: 8621,
      km: 6.4398,
      kcal: 451,
      weeklyAverage: 7824,
    );
    expect(
      s,
      'Kamu hari ini berhasil mencapai 8.621 langkah dengan jarak 6,4 km dan '
      'kamu sudah membakar kalori sebesar 451 kkal. Rata-rata langkah minggu '
      'ini adalah 7.824. Konsultasikan kepada Stevi untuk mendapatkan '
      'rekomendasi.',
    );
  });
}
