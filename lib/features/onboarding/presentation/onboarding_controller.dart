import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/domain/profile.dart';
import '../../profile/domain/profile_validators.dart';

enum StepTargetPreset {
  ringan('Ringan', 6000),
  moderat('Moderat', 10000),
  intensif('Intensif', 15000);

  const StepTargetPreset(this.label, this.steps);
  final String label;
  final int steps;
}

/// Pilihan hanya mengisi jam awal; sakelar tetap mati (BR-14, BR-16).
enum ActiveWindowPreset {
  pagi('Pagi', '06:00', '09:00'),
  sore('Sore', '16:00', '18:30'),
  fleksibel('Fleksibel', '05:00', '20:00');

  const ActiveWindowPreset(this.label, this.start, this.end);
  final String label;
  final String start;
  final String end;

  String get display => '${start.replaceAll(':', '.')}–${end.replaceAll(':', '.')}';
}

class OnboardingState {
  const OnboardingState({
    this.step = 0,
    this.nickname = '',
    this.gender,
    this.ageText = '',
    this.weightKg = 60,
    this.heightCm = 165,
    this.preset = StepTargetPreset.moderat,
    this.calorieTarget = 550,
    this.window = ActiveWindowPreset.fleksibel,
    this.showErrors = false,
    this.saving = false,
  });

  final int step; // 0 = profil, 1 = target
  final String nickname;
  final Gender? gender;
  final String ageText;
  final int weightKg;
  final int heightCm;
  final StepTargetPreset preset;
  final int calorieTarget;
  final ActiveWindowPreset window;
  final bool showErrors;
  final bool saving;

  String? get nicknameError => validateNickname(nickname);
  String? get ageError => validateAge(ageText);
  String? get genderError => gender == null ? 'Pilih jenis kelamin' : null;

  bool get step1Valid =>
      nicknameError == null && ageError == null && genderError == null;

  OnboardingState copyWith({
    int? step,
    String? nickname,
    Gender? gender,
    String? ageText,
    int? weightKg,
    int? heightCm,
    StepTargetPreset? preset,
    int? calorieTarget,
    ActiveWindowPreset? window,
    bool? showErrors,
    bool? saving,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      nickname: nickname ?? this.nickname,
      gender: gender ?? this.gender,
      ageText: ageText ?? this.ageText,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      preset: preset ?? this.preset,
      calorieTarget: calorieTarget ?? this.calorieTarget,
      window: window ?? this.window,
      showErrors: showErrors ?? this.showErrors,
      saving: saving ?? this.saving,
    );
  }
}

/// Status form onboarding. Tidak ada yang disimpan sampai "Konfirmasi";
/// menutup aplikasi sebelum itu mengulang dari langkah 1 (BR-03).
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void setNickname(String v) => state = state.copyWith(nickname: v);
  void setGender(Gender g) => state = state.copyWith(gender: g);
  void setAge(String v) => state = state.copyWith(ageText: v);

  void changeWeight(int delta) => state = state.copyWith(
        weightKg: (state.weightKg + delta)
            .clamp(ProfileLimits.weightMin, ProfileLimits.weightMax),
      );

  void changeHeight(int delta) => state = state.copyWith(
        heightCm: (state.heightCm + delta)
            .clamp(ProfileLimits.heightMin, ProfileLimits.heightMax),
      );

  void setPreset(StepTargetPreset p) => state = state.copyWith(preset: p);
  void setWindow(ActiveWindowPreset w) => state = state.copyWith(window: w);

  /// Kelipatan 50, rentang 100–3.000 (BR-05).
  void changeCalorie(int delta) => state = state.copyWith(
        calorieTarget: (state.calorieTarget + delta).clamp(100, 3000),
      );

  /// Lanjut ke langkah 2 bila langkah 1 valid; bila tidak, tampilkan galat.
  bool next() {
    if (!state.step1Valid) {
      state = state.copyWith(showErrors: true);
      return false;
    }
    state = state.copyWith(step: 1);
    return true;
  }

  void back() => state = state.copyWith(step: 0);

  void setSaving(bool v) => state = state.copyWith(saving: v);

  Profile buildProfile() => Profile(
        nickname: state.nickname.trim(),
        gender: state.gender!,
        age: int.parse(state.ageText.trim()),
        heightCm: state.heightCm.toDouble(),
        weightKg: state.weightKg.toDouble(),
        dailyStepTarget: state.preset.steps,
        dailyCalorieTarget: state.calorieTarget,
      );
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);
