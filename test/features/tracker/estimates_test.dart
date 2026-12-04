import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/features/profile/domain/profile.dart';
import 'package:stepper/features/tracker/domain/estimates.dart';

void main() {
  test('contoh BR-12: 8.621 langkah, 180 cm, 70 kg -> 6,4 km dan 451 kkal', () {
    final km = distanceKm(steps: 8621, heightCm: 180, gender: Gender.male);
    final kcal = caloriesKcal(
      steps: 8621,
      heightCm: 180,
      weightKg: 70,
      gender: Gender.male,
    );
    expect(formatKm(km), '6,4');
    expect(kcal, 451);
  });

  test('perempuan memakai faktor 0,413 (BR-11)', () {
    expect(strideLengthCm(heightCm: 160, gender: Gender.female), closeTo(66.08, 0.001));
    expect(strideLengthCm(heightCm: 160, gender: Gender.male), closeTo(66.4, 0.001));
  });

  test('0 langkah -> 0 km, 0 kkal', () {
    expect(distanceKm(steps: 0, heightCm: 170, gender: Gender.male), 0);
    expect(
      caloriesKcal(steps: 0, heightCm: 170, weightKg: 60, gender: Gender.male),
      0,
    );
  });
}
