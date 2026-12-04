enum Gender {
  male('laki_laki', 'Laki-laki'),
  female('perempuan', 'Perempuan');

  const Gender(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static Gender fromDb(String value) =>
      value == 'perempuan' ? Gender.female : Gender.male;
}

/// Data profil pengguna (satu per perangkat, BR-02).
class Profile {
  const Profile({
    required this.nickname,
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.dailyStepTarget,
    required this.dailyCalorieTarget,
    this.createdAt,
  });

  final String nickname;
  final Gender gender;
  final int age;
  final double heightCm;
  final double weightKg;
  final int dailyStepTarget;
  final int dailyCalorieTarget;

  /// Waktu onboarding (waktu lokal). Null saat profil baru dibuat di form;
  /// terisi saat dibaca dari database. Dipakai untuk BR-09.
  final DateTime? createdAt;
}