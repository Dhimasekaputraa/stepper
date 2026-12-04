import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/features/tracker/domain/week_summary.dart';

void main() {
  // 4 Des 2026 = Jumat. Minggu ini: Senin 30 Nov - Minggu 6 Des.
  final friday = DateTime(2026, 12, 4, 10, 30);

  group('mondayOf / sundayOf (BR-07)', () {
    test('Jumat -> Senin 30 Nov', () {
      expect(mondayOf(friday), DateTime(2026, 11, 30));
      expect(sundayOf(friday), DateTime(2026, 12, 6));
    });
    test('Minggu masih minggu yang sama dengan Senin sebelumnya', () {
      expect(mondayOf(DateTime(2026, 12, 6)), DateTime(2026, 11, 30));
    });
    test('Senin adalah Senin itu sendiri', () {
      expect(mondayOf(DateTime(2026, 11, 30, 23, 59)), DateTime(2026, 11, 30));
    });
  });

  group('buildWeek (BR-09)', () {
    test('rata-rata dibagi hari yang sudah berjalan, bukan 7', () {
      final w = buildWeek(
        today: friday,
        onboardingDate: DateTime(2026, 11, 1),
        stepsByDate: {
          '2026-11-30': 1000,
          '2026-12-01': 2000,
          '2026-12-02': 3000,
          '2026-12-03': 4000,
          '2026-12-04': 5000,
        },
      );
      expect(w.days.length, 7);
      expect(w.daysElapsed, 5);
      expect(w.totalSteps, 15000);
      expect(w.avgPerDay, 3000);
    });

    test('hari mendatang tidak dihitung dan tidak punya langkah', () {
      final w = buildWeek(
        today: friday,
        onboardingDate: DateTime(2026, 11, 1),
        stepsByDate: {'2026-12-05': 9999},
      );
      expect(w.days[5].counted, isFalse); // Sabtu
      expect(w.days[5].steps, 0);
      expect(w.days[6].counted, isFalse); // Minggu
    });

    test('hari sebelum tanggal onboarding diabaikan', () {
      final w = buildWeek(
        today: friday,
        onboardingDate: DateTime(2026, 12, 2, 8, 0), // Rabu
        stepsByDate: {
          '2026-12-01': 9999, // sebelum onboarding
          '2026-12-02': 300,
          '2026-12-03': 600,
          '2026-12-04': 900,
        },
      );
      expect(w.daysElapsed, 3);
      expect(w.days[0].counted, isFalse);
      expect(w.days[1].counted, isFalse);
      expect(w.totalSteps, 1800);
      expect(w.avgPerDay, 600);
    });

    test('hari berjalan tanpa catatan dihitung 0', () {
      final w = buildWeek(
        today: friday,
        onboardingDate: DateTime(2026, 11, 1),
        stepsByDate: {'2026-12-04': 1000},
      );
      expect(w.daysElapsed, 5);
      expect(w.avgPerDay, 200);
    });

    test('hari Senin: days_elapsed = 1', () {
      final w = buildWeek(
        today: DateTime(2026, 11, 30, 9),
        onboardingDate: DateTime(2026, 11, 1),
        stepsByDate: {'2026-11-30': 800},
      );
      expect(w.daysElapsed, 1);
      expect(w.avgPerDay, 800);
    });

    test('hari ini ditandai isToday', () {
      final w = buildWeek(
        today: friday,
        onboardingDate: DateTime(2026, 11, 1),
        stepsByDate: const {},
      );
      expect(w.days.where((d) => d.isToday).length, 1);
      expect(w.days[4].isToday, isTrue);
    });
  });
}
