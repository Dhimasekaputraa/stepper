import '../data/models/user_profile.dart';

double strideMeters(double heightCm, Gender gender) =>
    heightCm * (gender == Gender.male ? 0.415 : 0.413) / 100;

double distanceKm(int steps, double heightCm, Gender gender) =>
    steps * strideMeters(heightCm, gender) / 1000;

int estimateCalories(
  int steps,
  double heightCm,
  double weightKg,
  Gender gender,
) =>
    (distanceKm(steps, heightCm, gender) * weightKg * 0.9).round();

double progressRatio(int steps, int target) =>
    target <= 0 ? 0 : steps / target;
