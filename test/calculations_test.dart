import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/core/calculations.dart';
import 'package:stepper/core/formatters.dart';
import 'package:stepper/data/models/user_profile.dart';

void main() {
  group('formatInt', () {
    test('memakai titik sebagai pemisah ribuan', () {
      expect(formatInt(0), '0');
      expect(formatInt(999), '999');
      expect(formatInt(8621), '8.621');
      expect(formatInt(1000000), '1.000.000');
      expect(formatInt(-12345), '-12.345');
    });
  });

  group('formatDecimal', () {
    test('memakai koma desimal', () {
      expect(formatDecimal(6.84), '6,8');
      expect(formatDecimal(86.2, digits: 2), '86,20');
    });
  });

  group('kalkulasi', () {
    test('jarak dari tinggi badan', () {
      expect(distanceKm(10000, 170, Gender.male), closeTo(7.055, 0.001));
      expect(distanceKm(10000, 160, Gender.female), closeTo(6.608, 0.001));
    });

    test('estimasi kalori = jarak x berat x 0,9', () {
      final km = distanceKm(8621, 180, Gender.male);
      expect(estimateCalories(8621, 180, 70, Gender.male),
          (km * 70 * 0.9).round());
    });

    test('rasio capaian aman terhadap target 0', () {
      expect(progressRatio(5000, 10000), 0.5);
      expect(progressRatio(5000, 0), 0);
      expect(progressRatio(12000, 10000), 1.2);
    });
  });

  test('clampInt membatasi nilai', () {
    expect(clampInt(5, 10, 20), 10);
    expect(clampInt(25, 10, 20), 20);
    expect(clampInt(15, 10, 20), 15);
  });

  test('dateKey berformat YYYY-MM-DD', () {
    expect(dateKey(DateTime(2026, 12, 3)), '2026-12-03');
  });
}
