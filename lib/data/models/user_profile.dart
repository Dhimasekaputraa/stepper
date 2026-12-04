import '../constants.dart';

enum Gender {
  male('laki_laki', 'Laki-laki'),
  female('perempuan', 'Perempuan');

  const Gender(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static Gender fromDb(String value) => Gender.values.firstWhere(
        (g) => g.dbValue == value,
        orElse: () => Gender.male,
      );
}

class UserProfile {
  const UserProfile({
    required this.nickname,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.dailyStepTarget,
    required this.dailyCalorieTarget,
    required this.createdAt,
    required this.updatedAt,
  });

  final String nickname;
  final int age;
  final Gender gender;
  final double heightCm;
  final double weightKg;
  final int dailyStepTarget;
  final int dailyCalorieTarget;
  final int createdAt;
  final int updatedAt;

  UserProfile copyWith({
    String? nickname,
    int? age,
    Gender? gender,
    double? heightCm,
    double? weightKg,
    int? dailyStepTarget,
    int? dailyCalorieTarget,
    int? updatedAt,
  }) {
    return UserProfile(
      nickname: nickname ?? this.nickname,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      dailyStepTarget: dailyStepTarget ?? this.dailyStepTarget,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory UserProfile.fromMap(Map<String, Object?> m) {
    return UserProfile(
      nickname: m['nickname'] as String,
      age: (m['age'] as num).toInt(),
      gender: Gender.fromDb(m['gender'] as String),
      heightCm: (m['height_cm'] as num).toDouble(),
      weightKg: (m['weight_kg'] as num).toDouble(),
      dailyStepTarget: (m['daily_step_target'] as num).toInt(),
      dailyCalorieTarget: (m['daily_calorie_target'] as num).toInt(),
      createdAt: (m['created_at'] as num).toInt(),
      updatedAt: (m['updated_at'] as num).toInt(),
    );
  }

  Map<String, Object?> toMap() => {
        'id': kProfileId,
        'nickname': nickname,
        'age': age,
        'gender': gender.dbValue,
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'daily_step_target': dailyStepTarget,
        'daily_calorie_target': dailyCalorieTarget,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}
