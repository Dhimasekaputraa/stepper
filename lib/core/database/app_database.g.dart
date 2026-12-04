// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfileTable extends UserProfile
    with TableInfo<$UserProfileTable, UserProfileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfileTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyStepTargetMeta = const VerificationMeta(
    'dailyStepTarget',
  );
  @override
  late final GeneratedColumn<int> dailyStepTarget = GeneratedColumn<int>(
    'daily_step_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10000),
  );
  static const VerificationMeta _dailyCalorieTargetMeta =
      const VerificationMeta('dailyCalorieTarget');
  @override
  late final GeneratedColumn<int> dailyCalorieTarget = GeneratedColumn<int>(
    'daily_calorie_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nickname,
    age,
    gender,
    heightCm,
    weightKg,
    dailyStepTarget,
    dailyCalorieTarget,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    } else if (isInserting) {
      context.missing(_nicknameMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    } else if (isInserting) {
      context.missing(_genderMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('daily_step_target')) {
      context.handle(
        _dailyStepTargetMeta,
        dailyStepTarget.isAcceptableOrUnknown(
          data['daily_step_target']!,
          _dailyStepTargetMeta,
        ),
      );
    }
    if (data.containsKey('daily_calorie_target')) {
      context.handle(
        _dailyCalorieTargetMeta,
        dailyCalorieTarget.isAcceptableOrUnknown(
          data['daily_calorie_target']!,
          _dailyCalorieTargetMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      dailyStepTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_step_target'],
      )!,
      dailyCalorieTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_calorie_target'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserProfileTable createAlias(String alias) {
    return $UserProfileTable(attachedDatabase, alias);
  }
}

class UserProfileData extends DataClass implements Insertable<UserProfileData> {
  final int id;
  final String nickname;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final int dailyStepTarget;
  final int dailyCalorieTarget;
  final int createdAt;
  final int updatedAt;
  const UserProfileData({
    required this.id,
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
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nickname'] = Variable<String>(nickname);
    map['age'] = Variable<int>(age);
    map['gender'] = Variable<String>(gender);
    map['height_cm'] = Variable<double>(heightCm);
    map['weight_kg'] = Variable<double>(weightKg);
    map['daily_step_target'] = Variable<int>(dailyStepTarget);
    map['daily_calorie_target'] = Variable<int>(dailyCalorieTarget);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  UserProfileCompanion toCompanion(bool nullToAbsent) {
    return UserProfileCompanion(
      id: Value(id),
      nickname: Value(nickname),
      age: Value(age),
      gender: Value(gender),
      heightCm: Value(heightCm),
      weightKg: Value(weightKg),
      dailyStepTarget: Value(dailyStepTarget),
      dailyCalorieTarget: Value(dailyCalorieTarget),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProfileData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileData(
      id: serializer.fromJson<int>(json['id']),
      nickname: serializer.fromJson<String>(json['nickname']),
      age: serializer.fromJson<int>(json['age']),
      gender: serializer.fromJson<String>(json['gender']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      dailyStepTarget: serializer.fromJson<int>(json['dailyStepTarget']),
      dailyCalorieTarget: serializer.fromJson<int>(json['dailyCalorieTarget']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nickname': serializer.toJson<String>(nickname),
      'age': serializer.toJson<int>(age),
      'gender': serializer.toJson<String>(gender),
      'heightCm': serializer.toJson<double>(heightCm),
      'weightKg': serializer.toJson<double>(weightKg),
      'dailyStepTarget': serializer.toJson<int>(dailyStepTarget),
      'dailyCalorieTarget': serializer.toJson<int>(dailyCalorieTarget),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  UserProfileData copyWith({
    int? id,
    String? nickname,
    int? age,
    String? gender,
    double? heightCm,
    double? weightKg,
    int? dailyStepTarget,
    int? dailyCalorieTarget,
    int? createdAt,
    int? updatedAt,
  }) => UserProfileData(
    id: id ?? this.id,
    nickname: nickname ?? this.nickname,
    age: age ?? this.age,
    gender: gender ?? this.gender,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    dailyStepTarget: dailyStepTarget ?? this.dailyStepTarget,
    dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserProfileData copyWithCompanion(UserProfileCompanion data) {
    return UserProfileData(
      id: data.id.present ? data.id.value : this.id,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      age: data.age.present ? data.age.value : this.age,
      gender: data.gender.present ? data.gender.value : this.gender,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      dailyStepTarget: data.dailyStepTarget.present
          ? data.dailyStepTarget.value
          : this.dailyStepTarget,
      dailyCalorieTarget: data.dailyCalorieTarget.present
          ? data.dailyCalorieTarget.value
          : this.dailyCalorieTarget,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileData(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('age: $age, ')
          ..write('gender: $gender, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('dailyStepTarget: $dailyStepTarget, ')
          ..write('dailyCalorieTarget: $dailyCalorieTarget, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nickname,
    age,
    gender,
    heightCm,
    weightKg,
    dailyStepTarget,
    dailyCalorieTarget,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileData &&
          other.id == this.id &&
          other.nickname == this.nickname &&
          other.age == this.age &&
          other.gender == this.gender &&
          other.heightCm == this.heightCm &&
          other.weightKg == this.weightKg &&
          other.dailyStepTarget == this.dailyStepTarget &&
          other.dailyCalorieTarget == this.dailyCalorieTarget &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserProfileCompanion extends UpdateCompanion<UserProfileData> {
  final Value<int> id;
  final Value<String> nickname;
  final Value<int> age;
  final Value<String> gender;
  final Value<double> heightCm;
  final Value<double> weightKg;
  final Value<int> dailyStepTarget;
  final Value<int> dailyCalorieTarget;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const UserProfileCompanion({
    this.id = const Value.absent(),
    this.nickname = const Value.absent(),
    this.age = const Value.absent(),
    this.gender = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.dailyStepTarget = const Value.absent(),
    this.dailyCalorieTarget = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserProfileCompanion.insert({
    this.id = const Value.absent(),
    required String nickname,
    required int age,
    required String gender,
    required double heightCm,
    required double weightKg,
    this.dailyStepTarget = const Value.absent(),
    this.dailyCalorieTarget = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : nickname = Value(nickname),
       age = Value(age),
       gender = Value(gender),
       heightCm = Value(heightCm),
       weightKg = Value(weightKg),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserProfileData> custom({
    Expression<int>? id,
    Expression<String>? nickname,
    Expression<int>? age,
    Expression<String>? gender,
    Expression<double>? heightCm,
    Expression<double>? weightKg,
    Expression<int>? dailyStepTarget,
    Expression<int>? dailyCalorieTarget,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nickname != null) 'nickname': nickname,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (dailyStepTarget != null) 'daily_step_target': dailyStepTarget,
      if (dailyCalorieTarget != null)
        'daily_calorie_target': dailyCalorieTarget,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserProfileCompanion copyWith({
    Value<int>? id,
    Value<String>? nickname,
    Value<int>? age,
    Value<String>? gender,
    Value<double>? heightCm,
    Value<double>? weightKg,
    Value<int>? dailyStepTarget,
    Value<int>? dailyCalorieTarget,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return UserProfileCompanion(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      dailyStepTarget: dailyStepTarget ?? this.dailyStepTarget,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (dailyStepTarget.present) {
      map['daily_step_target'] = Variable<int>(dailyStepTarget.value);
    }
    if (dailyCalorieTarget.present) {
      map['daily_calorie_target'] = Variable<int>(dailyCalorieTarget.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileCompanion(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('age: $age, ')
          ..write('gender: $gender, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('dailyStepTarget: $dailyStepTarget, ')
          ..write('dailyCalorieTarget: $dailyCalorieTarget, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTable extends UserSettings
    with TableInfo<$UserSettingsTable, UserSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_profile (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _aiConsentGivenMeta = const VerificationMeta(
    'aiConsentGiven',
  );
  @override
  late final GeneratedColumn<bool> aiConsentGiven = GeneratedColumn<bool>(
    'ai_consent_given',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ai_consent_given" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _aiConsentAtMeta = const VerificationMeta(
    'aiConsentAt',
  );
  @override
  late final GeneratedColumn<int> aiConsentAt = GeneratedColumn<int>(
    'ai_consent_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weeklySummaryEnabledMeta =
      const VerificationMeta('weeklySummaryEnabled');
  @override
  late final GeneratedColumn<bool> weeklySummaryEnabled = GeneratedColumn<bool>(
    'weekly_summary_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("weekly_summary_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _weeklySummaryTimeMeta = const VerificationMeta(
    'weeklySummaryTime',
  );
  @override
  late final GeneratedColumn<String> weeklySummaryTime =
      GeneratedColumn<String>(
        'weekly_summary_time',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('08:00'),
      );
  static const VerificationMeta _bellHintSeenMeta = const VerificationMeta(
    'bellHintSeen',
  );
  @override
  late final GeneratedColumn<bool> bellHintSeen = GeneratedColumn<bool>(
    'bell_hint_seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bell_hint_seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    aiConsentGiven,
    aiConsentAt,
    weeklySummaryEnabled,
    weeklySummaryTime,
    bellHintSeen,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('ai_consent_given')) {
      context.handle(
        _aiConsentGivenMeta,
        aiConsentGiven.isAcceptableOrUnknown(
          data['ai_consent_given']!,
          _aiConsentGivenMeta,
        ),
      );
    }
    if (data.containsKey('ai_consent_at')) {
      context.handle(
        _aiConsentAtMeta,
        aiConsentAt.isAcceptableOrUnknown(
          data['ai_consent_at']!,
          _aiConsentAtMeta,
        ),
      );
    }
    if (data.containsKey('weekly_summary_enabled')) {
      context.handle(
        _weeklySummaryEnabledMeta,
        weeklySummaryEnabled.isAcceptableOrUnknown(
          data['weekly_summary_enabled']!,
          _weeklySummaryEnabledMeta,
        ),
      );
    }
    if (data.containsKey('weekly_summary_time')) {
      context.handle(
        _weeklySummaryTimeMeta,
        weeklySummaryTime.isAcceptableOrUnknown(
          data['weekly_summary_time']!,
          _weeklySummaryTimeMeta,
        ),
      );
    }
    if (data.containsKey('bell_hint_seen')) {
      context.handle(
        _bellHintSeenMeta,
        bellHintSeen.isAcceptableOrUnknown(
          data['bell_hint_seen']!,
          _bellHintSeenMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId};
  @override
  UserSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSetting(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      aiConsentGiven: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ai_consent_given'],
      )!,
      aiConsentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ai_consent_at'],
      ),
      weeklySummaryEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}weekly_summary_enabled'],
      )!,
      weeklySummaryTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekly_summary_time'],
      )!,
      bellHintSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bell_hint_seen'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }
}

class UserSetting extends DataClass implements Insertable<UserSetting> {
  final int profileId;
  final bool aiConsentGiven;
  final int? aiConsentAt;
  final bool weeklySummaryEnabled;
  final String weeklySummaryTime;
  final bool bellHintSeen;
  final int updatedAt;
  const UserSetting({
    required this.profileId,
    required this.aiConsentGiven,
    this.aiConsentAt,
    required this.weeklySummaryEnabled,
    required this.weeklySummaryTime,
    required this.bellHintSeen,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['ai_consent_given'] = Variable<bool>(aiConsentGiven);
    if (!nullToAbsent || aiConsentAt != null) {
      map['ai_consent_at'] = Variable<int>(aiConsentAt);
    }
    map['weekly_summary_enabled'] = Variable<bool>(weeklySummaryEnabled);
    map['weekly_summary_time'] = Variable<String>(weeklySummaryTime);
    map['bell_hint_seen'] = Variable<bool>(bellHintSeen);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(
      profileId: Value(profileId),
      aiConsentGiven: Value(aiConsentGiven),
      aiConsentAt: aiConsentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(aiConsentAt),
      weeklySummaryEnabled: Value(weeklySummaryEnabled),
      weeklySummaryTime: Value(weeklySummaryTime),
      bellHintSeen: Value(bellHintSeen),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSetting(
      profileId: serializer.fromJson<int>(json['profileId']),
      aiConsentGiven: serializer.fromJson<bool>(json['aiConsentGiven']),
      aiConsentAt: serializer.fromJson<int?>(json['aiConsentAt']),
      weeklySummaryEnabled: serializer.fromJson<bool>(
        json['weeklySummaryEnabled'],
      ),
      weeklySummaryTime: serializer.fromJson<String>(json['weeklySummaryTime']),
      bellHintSeen: serializer.fromJson<bool>(json['bellHintSeen']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'aiConsentGiven': serializer.toJson<bool>(aiConsentGiven),
      'aiConsentAt': serializer.toJson<int?>(aiConsentAt),
      'weeklySummaryEnabled': serializer.toJson<bool>(weeklySummaryEnabled),
      'weeklySummaryTime': serializer.toJson<String>(weeklySummaryTime),
      'bellHintSeen': serializer.toJson<bool>(bellHintSeen),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  UserSetting copyWith({
    int? profileId,
    bool? aiConsentGiven,
    Value<int?> aiConsentAt = const Value.absent(),
    bool? weeklySummaryEnabled,
    String? weeklySummaryTime,
    bool? bellHintSeen,
    int? updatedAt,
  }) => UserSetting(
    profileId: profileId ?? this.profileId,
    aiConsentGiven: aiConsentGiven ?? this.aiConsentGiven,
    aiConsentAt: aiConsentAt.present ? aiConsentAt.value : this.aiConsentAt,
    weeklySummaryEnabled: weeklySummaryEnabled ?? this.weeklySummaryEnabled,
    weeklySummaryTime: weeklySummaryTime ?? this.weeklySummaryTime,
    bellHintSeen: bellHintSeen ?? this.bellHintSeen,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserSetting copyWithCompanion(UserSettingsCompanion data) {
    return UserSetting(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      aiConsentGiven: data.aiConsentGiven.present
          ? data.aiConsentGiven.value
          : this.aiConsentGiven,
      aiConsentAt: data.aiConsentAt.present
          ? data.aiConsentAt.value
          : this.aiConsentAt,
      weeklySummaryEnabled: data.weeklySummaryEnabled.present
          ? data.weeklySummaryEnabled.value
          : this.weeklySummaryEnabled,
      weeklySummaryTime: data.weeklySummaryTime.present
          ? data.weeklySummaryTime.value
          : this.weeklySummaryTime,
      bellHintSeen: data.bellHintSeen.present
          ? data.bellHintSeen.value
          : this.bellHintSeen,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSetting(')
          ..write('profileId: $profileId, ')
          ..write('aiConsentGiven: $aiConsentGiven, ')
          ..write('aiConsentAt: $aiConsentAt, ')
          ..write('weeklySummaryEnabled: $weeklySummaryEnabled, ')
          ..write('weeklySummaryTime: $weeklySummaryTime, ')
          ..write('bellHintSeen: $bellHintSeen, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    aiConsentGiven,
    aiConsentAt,
    weeklySummaryEnabled,
    weeklySummaryTime,
    bellHintSeen,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSetting &&
          other.profileId == this.profileId &&
          other.aiConsentGiven == this.aiConsentGiven &&
          other.aiConsentAt == this.aiConsentAt &&
          other.weeklySummaryEnabled == this.weeklySummaryEnabled &&
          other.weeklySummaryTime == this.weeklySummaryTime &&
          other.bellHintSeen == this.bellHintSeen &&
          other.updatedAt == this.updatedAt);
}

class UserSettingsCompanion extends UpdateCompanion<UserSetting> {
  final Value<int> profileId;
  final Value<bool> aiConsentGiven;
  final Value<int?> aiConsentAt;
  final Value<bool> weeklySummaryEnabled;
  final Value<String> weeklySummaryTime;
  final Value<bool> bellHintSeen;
  final Value<int> updatedAt;
  const UserSettingsCompanion({
    this.profileId = const Value.absent(),
    this.aiConsentGiven = const Value.absent(),
    this.aiConsentAt = const Value.absent(),
    this.weeklySummaryEnabled = const Value.absent(),
    this.weeklySummaryTime = const Value.absent(),
    this.bellHintSeen = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    this.profileId = const Value.absent(),
    this.aiConsentGiven = const Value.absent(),
    this.aiConsentAt = const Value.absent(),
    this.weeklySummaryEnabled = const Value.absent(),
    this.weeklySummaryTime = const Value.absent(),
    this.bellHintSeen = const Value.absent(),
    required int updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<UserSetting> custom({
    Expression<int>? profileId,
    Expression<bool>? aiConsentGiven,
    Expression<int>? aiConsentAt,
    Expression<bool>? weeklySummaryEnabled,
    Expression<String>? weeklySummaryTime,
    Expression<bool>? bellHintSeen,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (aiConsentGiven != null) 'ai_consent_given': aiConsentGiven,
      if (aiConsentAt != null) 'ai_consent_at': aiConsentAt,
      if (weeklySummaryEnabled != null)
        'weekly_summary_enabled': weeklySummaryEnabled,
      if (weeklySummaryTime != null) 'weekly_summary_time': weeklySummaryTime,
      if (bellHintSeen != null) 'bell_hint_seen': bellHintSeen,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserSettingsCompanion copyWith({
    Value<int>? profileId,
    Value<bool>? aiConsentGiven,
    Value<int?>? aiConsentAt,
    Value<bool>? weeklySummaryEnabled,
    Value<String>? weeklySummaryTime,
    Value<bool>? bellHintSeen,
    Value<int>? updatedAt,
  }) {
    return UserSettingsCompanion(
      profileId: profileId ?? this.profileId,
      aiConsentGiven: aiConsentGiven ?? this.aiConsentGiven,
      aiConsentAt: aiConsentAt ?? this.aiConsentAt,
      weeklySummaryEnabled: weeklySummaryEnabled ?? this.weeklySummaryEnabled,
      weeklySummaryTime: weeklySummaryTime ?? this.weeklySummaryTime,
      bellHintSeen: bellHintSeen ?? this.bellHintSeen,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (aiConsentGiven.present) {
      map['ai_consent_given'] = Variable<bool>(aiConsentGiven.value);
    }
    if (aiConsentAt.present) {
      map['ai_consent_at'] = Variable<int>(aiConsentAt.value);
    }
    if (weeklySummaryEnabled.present) {
      map['weekly_summary_enabled'] = Variable<bool>(
        weeklySummaryEnabled.value,
      );
    }
    if (weeklySummaryTime.present) {
      map['weekly_summary_time'] = Variable<String>(weeklySummaryTime.value);
    }
    if (bellHintSeen.present) {
      map['bell_hint_seen'] = Variable<bool>(bellHintSeen.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('aiConsentGiven: $aiConsentGiven, ')
          ..write('aiConsentAt: $aiConsentAt, ')
          ..write('weeklySummaryEnabled: $weeklySummaryEnabled, ')
          ..write('weeklySummaryTime: $weeklySummaryTime, ')
          ..write('bellHintSeen: $bellHintSeen, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ReminderSettingsTable extends ReminderSettings
    with TableInfo<$ReminderSettingsTable, ReminderSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_profile (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idleIntervalMinutesMeta =
      const VerificationMeta('idleIntervalMinutes');
  @override
  late final GeneratedColumn<int> idleIntervalMinutes = GeneratedColumn<int>(
    'idle_interval_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _activeWindowEnabledMeta =
      const VerificationMeta('activeWindowEnabled');
  @override
  late final GeneratedColumn<bool> activeWindowEnabled = GeneratedColumn<bool>(
    'active_window_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active_window_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _activeStartMeta = const VerificationMeta(
    'activeStart',
  );
  @override
  late final GeneratedColumn<String> activeStart = GeneratedColumn<String>(
    'active_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeEndMeta = const VerificationMeta(
    'activeEnd',
  );
  @override
  late final GeneratedColumn<String> activeEnd = GeneratedColumn<String>(
    'active_end',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    reminderEnabled,
    idleIntervalMinutes,
    activeWindowEnabled,
    activeStart,
    activeEnd,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('idle_interval_minutes')) {
      context.handle(
        _idleIntervalMinutesMeta,
        idleIntervalMinutes.isAcceptableOrUnknown(
          data['idle_interval_minutes']!,
          _idleIntervalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('active_window_enabled')) {
      context.handle(
        _activeWindowEnabledMeta,
        activeWindowEnabled.isAcceptableOrUnknown(
          data['active_window_enabled']!,
          _activeWindowEnabledMeta,
        ),
      );
    }
    if (data.containsKey('active_start')) {
      context.handle(
        _activeStartMeta,
        activeStart.isAcceptableOrUnknown(
          data['active_start']!,
          _activeStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeStartMeta);
    }
    if (data.containsKey('active_end')) {
      context.handle(
        _activeEndMeta,
        activeEnd.isAcceptableOrUnknown(data['active_end']!, _activeEndMeta),
      );
    } else if (isInserting) {
      context.missing(_activeEndMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId};
  @override
  ReminderSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderSetting(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      idleIntervalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}idle_interval_minutes'],
      )!,
      activeWindowEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active_window_enabled'],
      )!,
      activeStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_start'],
      )!,
      activeEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_end'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReminderSettingsTable createAlias(String alias) {
    return $ReminderSettingsTable(attachedDatabase, alias);
  }
}

class ReminderSetting extends DataClass implements Insertable<ReminderSetting> {
  final int profileId;
  final bool reminderEnabled;
  final int idleIntervalMinutes;
  final bool activeWindowEnabled;
  final String activeStart;
  final String activeEnd;
  final int updatedAt;
  const ReminderSetting({
    required this.profileId,
    required this.reminderEnabled,
    required this.idleIntervalMinutes,
    required this.activeWindowEnabled,
    required this.activeStart,
    required this.activeEnd,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['idle_interval_minutes'] = Variable<int>(idleIntervalMinutes);
    map['active_window_enabled'] = Variable<bool>(activeWindowEnabled);
    map['active_start'] = Variable<String>(activeStart);
    map['active_end'] = Variable<String>(activeEnd);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ReminderSettingsCompanion toCompanion(bool nullToAbsent) {
    return ReminderSettingsCompanion(
      profileId: Value(profileId),
      reminderEnabled: Value(reminderEnabled),
      idleIntervalMinutes: Value(idleIntervalMinutes),
      activeWindowEnabled: Value(activeWindowEnabled),
      activeStart: Value(activeStart),
      activeEnd: Value(activeEnd),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReminderSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderSetting(
      profileId: serializer.fromJson<int>(json['profileId']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      idleIntervalMinutes: serializer.fromJson<int>(
        json['idleIntervalMinutes'],
      ),
      activeWindowEnabled: serializer.fromJson<bool>(
        json['activeWindowEnabled'],
      ),
      activeStart: serializer.fromJson<String>(json['activeStart']),
      activeEnd: serializer.fromJson<String>(json['activeEnd']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'idleIntervalMinutes': serializer.toJson<int>(idleIntervalMinutes),
      'activeWindowEnabled': serializer.toJson<bool>(activeWindowEnabled),
      'activeStart': serializer.toJson<String>(activeStart),
      'activeEnd': serializer.toJson<String>(activeEnd),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ReminderSetting copyWith({
    int? profileId,
    bool? reminderEnabled,
    int? idleIntervalMinutes,
    bool? activeWindowEnabled,
    String? activeStart,
    String? activeEnd,
    int? updatedAt,
  }) => ReminderSetting(
    profileId: profileId ?? this.profileId,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    idleIntervalMinutes: idleIntervalMinutes ?? this.idleIntervalMinutes,
    activeWindowEnabled: activeWindowEnabled ?? this.activeWindowEnabled,
    activeStart: activeStart ?? this.activeStart,
    activeEnd: activeEnd ?? this.activeEnd,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReminderSetting copyWithCompanion(ReminderSettingsCompanion data) {
    return ReminderSetting(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      idleIntervalMinutes: data.idleIntervalMinutes.present
          ? data.idleIntervalMinutes.value
          : this.idleIntervalMinutes,
      activeWindowEnabled: data.activeWindowEnabled.present
          ? data.activeWindowEnabled.value
          : this.activeWindowEnabled,
      activeStart: data.activeStart.present
          ? data.activeStart.value
          : this.activeStart,
      activeEnd: data.activeEnd.present ? data.activeEnd.value : this.activeEnd,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderSetting(')
          ..write('profileId: $profileId, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('idleIntervalMinutes: $idleIntervalMinutes, ')
          ..write('activeWindowEnabled: $activeWindowEnabled, ')
          ..write('activeStart: $activeStart, ')
          ..write('activeEnd: $activeEnd, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    reminderEnabled,
    idleIntervalMinutes,
    activeWindowEnabled,
    activeStart,
    activeEnd,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderSetting &&
          other.profileId == this.profileId &&
          other.reminderEnabled == this.reminderEnabled &&
          other.idleIntervalMinutes == this.idleIntervalMinutes &&
          other.activeWindowEnabled == this.activeWindowEnabled &&
          other.activeStart == this.activeStart &&
          other.activeEnd == this.activeEnd &&
          other.updatedAt == this.updatedAt);
}

class ReminderSettingsCompanion extends UpdateCompanion<ReminderSetting> {
  final Value<int> profileId;
  final Value<bool> reminderEnabled;
  final Value<int> idleIntervalMinutes;
  final Value<bool> activeWindowEnabled;
  final Value<String> activeStart;
  final Value<String> activeEnd;
  final Value<int> updatedAt;
  const ReminderSettingsCompanion({
    this.profileId = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.idleIntervalMinutes = const Value.absent(),
    this.activeWindowEnabled = const Value.absent(),
    this.activeStart = const Value.absent(),
    this.activeEnd = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReminderSettingsCompanion.insert({
    this.profileId = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.idleIntervalMinutes = const Value.absent(),
    this.activeWindowEnabled = const Value.absent(),
    required String activeStart,
    required String activeEnd,
    required int updatedAt,
  }) : activeStart = Value(activeStart),
       activeEnd = Value(activeEnd),
       updatedAt = Value(updatedAt);
  static Insertable<ReminderSetting> custom({
    Expression<int>? profileId,
    Expression<bool>? reminderEnabled,
    Expression<int>? idleIntervalMinutes,
    Expression<bool>? activeWindowEnabled,
    Expression<String>? activeStart,
    Expression<String>? activeEnd,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (idleIntervalMinutes != null)
        'idle_interval_minutes': idleIntervalMinutes,
      if (activeWindowEnabled != null)
        'active_window_enabled': activeWindowEnabled,
      if (activeStart != null) 'active_start': activeStart,
      if (activeEnd != null) 'active_end': activeEnd,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReminderSettingsCompanion copyWith({
    Value<int>? profileId,
    Value<bool>? reminderEnabled,
    Value<int>? idleIntervalMinutes,
    Value<bool>? activeWindowEnabled,
    Value<String>? activeStart,
    Value<String>? activeEnd,
    Value<int>? updatedAt,
  }) {
    return ReminderSettingsCompanion(
      profileId: profileId ?? this.profileId,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      idleIntervalMinutes: idleIntervalMinutes ?? this.idleIntervalMinutes,
      activeWindowEnabled: activeWindowEnabled ?? this.activeWindowEnabled,
      activeStart: activeStart ?? this.activeStart,
      activeEnd: activeEnd ?? this.activeEnd,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (idleIntervalMinutes.present) {
      map['idle_interval_minutes'] = Variable<int>(idleIntervalMinutes.value);
    }
    if (activeWindowEnabled.present) {
      map['active_window_enabled'] = Variable<bool>(activeWindowEnabled.value);
    }
    if (activeStart.present) {
      map['active_start'] = Variable<String>(activeStart.value);
    }
    if (activeEnd.present) {
      map['active_end'] = Variable<String>(activeEnd.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderSettingsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('idleIntervalMinutes: $idleIntervalMinutes, ')
          ..write('activeWindowEnabled: $activeWindowEnabled, ')
          ..write('activeStart: $activeStart, ')
          ..write('activeEnd: $activeEnd, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TrackerStateTable extends TrackerState
    with TableInfo<$TrackerStateTable, TrackerStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackerStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_profile (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lastSensorTotalMeta = const VerificationMeta(
    'lastSensorTotal',
  );
  @override
  late final GeneratedColumn<int> lastSensorTotal = GeneratedColumn<int>(
    'last_sensor_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReadAtMeta = const VerificationMeta(
    'lastReadAt',
  );
  @override
  late final GeneratedColumn<int> lastReadAt = GeneratedColumn<int>(
    'last_read_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    lastSensorTotal,
    lastReadAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracker_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackerStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('last_sensor_total')) {
      context.handle(
        _lastSensorTotalMeta,
        lastSensorTotal.isAcceptableOrUnknown(
          data['last_sensor_total']!,
          _lastSensorTotalMeta,
        ),
      );
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
        _lastReadAtMeta,
        lastReadAt.isAcceptableOrUnknown(
          data['last_read_at']!,
          _lastReadAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId};
  @override
  TrackerStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackerStateData(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      lastSensorTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sensor_total'],
      ),
      lastReadAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_read_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TrackerStateTable createAlias(String alias) {
    return $TrackerStateTable(attachedDatabase, alias);
  }
}

class TrackerStateData extends DataClass
    implements Insertable<TrackerStateData> {
  final int profileId;

  /// Null = belum ada baseline; pembacaan berikutnya menjadi baseline.
  final int? lastSensorTotal;
  final int? lastReadAt;
  final int updatedAt;
  const TrackerStateData({
    required this.profileId,
    this.lastSensorTotal,
    this.lastReadAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    if (!nullToAbsent || lastSensorTotal != null) {
      map['last_sensor_total'] = Variable<int>(lastSensorTotal);
    }
    if (!nullToAbsent || lastReadAt != null) {
      map['last_read_at'] = Variable<int>(lastReadAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TrackerStateCompanion toCompanion(bool nullToAbsent) {
    return TrackerStateCompanion(
      profileId: Value(profileId),
      lastSensorTotal: lastSensorTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSensorTotal),
      lastReadAt: lastReadAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TrackerStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackerStateData(
      profileId: serializer.fromJson<int>(json['profileId']),
      lastSensorTotal: serializer.fromJson<int?>(json['lastSensorTotal']),
      lastReadAt: serializer.fromJson<int?>(json['lastReadAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'lastSensorTotal': serializer.toJson<int?>(lastSensorTotal),
      'lastReadAt': serializer.toJson<int?>(lastReadAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  TrackerStateData copyWith({
    int? profileId,
    Value<int?> lastSensorTotal = const Value.absent(),
    Value<int?> lastReadAt = const Value.absent(),
    int? updatedAt,
  }) => TrackerStateData(
    profileId: profileId ?? this.profileId,
    lastSensorTotal: lastSensorTotal.present
        ? lastSensorTotal.value
        : this.lastSensorTotal,
    lastReadAt: lastReadAt.present ? lastReadAt.value : this.lastReadAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TrackerStateData copyWithCompanion(TrackerStateCompanion data) {
    return TrackerStateData(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      lastSensorTotal: data.lastSensorTotal.present
          ? data.lastSensorTotal.value
          : this.lastSensorTotal,
      lastReadAt: data.lastReadAt.present
          ? data.lastReadAt.value
          : this.lastReadAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackerStateData(')
          ..write('profileId: $profileId, ')
          ..write('lastSensorTotal: $lastSensorTotal, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(profileId, lastSensorTotal, lastReadAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackerStateData &&
          other.profileId == this.profileId &&
          other.lastSensorTotal == this.lastSensorTotal &&
          other.lastReadAt == this.lastReadAt &&
          other.updatedAt == this.updatedAt);
}

class TrackerStateCompanion extends UpdateCompanion<TrackerStateData> {
  final Value<int> profileId;
  final Value<int?> lastSensorTotal;
  final Value<int?> lastReadAt;
  final Value<int> updatedAt;
  const TrackerStateCompanion({
    this.profileId = const Value.absent(),
    this.lastSensorTotal = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TrackerStateCompanion.insert({
    this.profileId = const Value.absent(),
    this.lastSensorTotal = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    required int updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<TrackerStateData> custom({
    Expression<int>? profileId,
    Expression<int>? lastSensorTotal,
    Expression<int>? lastReadAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (lastSensorTotal != null) 'last_sensor_total': lastSensorTotal,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TrackerStateCompanion copyWith({
    Value<int>? profileId,
    Value<int?>? lastSensorTotal,
    Value<int?>? lastReadAt,
    Value<int>? updatedAt,
  }) {
    return TrackerStateCompanion(
      profileId: profileId ?? this.profileId,
      lastSensorTotal: lastSensorTotal ?? this.lastSensorTotal,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (lastSensorTotal.present) {
      map['last_sensor_total'] = Variable<int>(lastSensorTotal.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<int>(lastReadAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackerStateCompanion(')
          ..write('profileId: $profileId, ')
          ..write('lastSensorTotal: $lastSensorTotal, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StepLogsTable extends StepLogs with TableInfo<$StepLogsTable, StepLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_profile (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<int> loggedAt = GeneratedColumn<int>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logDateMeta = const VerificationMeta(
    'logDate',
  );
  @override
  late final GeneratedColumn<String> logDate = GeneratedColumn<String>(
    'log_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sensorTotalMeta = const VerificationMeta(
    'sensorTotal',
  );
  @override
  late final GeneratedColumn<int> sensorTotal = GeneratedColumn<int>(
    'sensor_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    loggedAt,
    logDate,
    steps,
    sensorTotal,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'step_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<StepLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('log_date')) {
      context.handle(
        _logDateMeta,
        logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta),
      );
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    if (data.containsKey('sensor_total')) {
      context.handle(
        _sensorTotalMeta,
        sensorTotal.isAcceptableOrUnknown(
          data['sensor_total']!,
          _sensorTotalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sensorTotalMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StepLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at'],
      )!,
      logDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log_date'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
      sensorTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sensor_total'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $StepLogsTable createAlias(String alias) {
    return $StepLogsTable(attachedDatabase, alias);
  }
}

class StepLog extends DataClass implements Insertable<StepLog> {
  final int id;
  final int profileId;
  final int loggedAt;
  final String logDate;
  final int steps;
  final int sensorTotal;
  final String source;
  const StepLog({
    required this.id,
    required this.profileId,
    required this.loggedAt,
    required this.logDate,
    required this.steps,
    required this.sensorTotal,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    map['logged_at'] = Variable<int>(loggedAt);
    map['log_date'] = Variable<String>(logDate);
    map['steps'] = Variable<int>(steps);
    map['sensor_total'] = Variable<int>(sensorTotal);
    map['source'] = Variable<String>(source);
    return map;
  }

  StepLogsCompanion toCompanion(bool nullToAbsent) {
    return StepLogsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      loggedAt: Value(loggedAt),
      logDate: Value(logDate),
      steps: Value(steps),
      sensorTotal: Value(sensorTotal),
      source: Value(source),
    );
  }

  factory StepLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepLog(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      loggedAt: serializer.fromJson<int>(json['loggedAt']),
      logDate: serializer.fromJson<String>(json['logDate']),
      steps: serializer.fromJson<int>(json['steps']),
      sensorTotal: serializer.fromJson<int>(json['sensorTotal']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'loggedAt': serializer.toJson<int>(loggedAt),
      'logDate': serializer.toJson<String>(logDate),
      'steps': serializer.toJson<int>(steps),
      'sensorTotal': serializer.toJson<int>(sensorTotal),
      'source': serializer.toJson<String>(source),
    };
  }

  StepLog copyWith({
    int? id,
    int? profileId,
    int? loggedAt,
    String? logDate,
    int? steps,
    int? sensorTotal,
    String? source,
  }) => StepLog(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    loggedAt: loggedAt ?? this.loggedAt,
    logDate: logDate ?? this.logDate,
    steps: steps ?? this.steps,
    sensorTotal: sensorTotal ?? this.sensorTotal,
    source: source ?? this.source,
  );
  StepLog copyWithCompanion(StepLogsCompanion data) {
    return StepLog(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      steps: data.steps.present ? data.steps.value : this.steps,
      sensorTotal: data.sensorTotal.present
          ? data.sensorTotal.value
          : this.sensorTotal,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepLog(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('logDate: $logDate, ')
          ..write('steps: $steps, ')
          ..write('sensorTotal: $sensorTotal, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, profileId, loggedAt, logDate, steps, sensorTotal, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepLog &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.loggedAt == this.loggedAt &&
          other.logDate == this.logDate &&
          other.steps == this.steps &&
          other.sensorTotal == this.sensorTotal &&
          other.source == this.source);
}

class StepLogsCompanion extends UpdateCompanion<StepLog> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<int> loggedAt;
  final Value<String> logDate;
  final Value<int> steps;
  final Value<int> sensorTotal;
  final Value<String> source;
  const StepLogsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.logDate = const Value.absent(),
    this.steps = const Value.absent(),
    this.sensorTotal = const Value.absent(),
    this.source = const Value.absent(),
  });
  StepLogsCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    required int loggedAt,
    required String logDate,
    required int steps,
    required int sensorTotal,
    required String source,
  }) : profileId = Value(profileId),
       loggedAt = Value(loggedAt),
       logDate = Value(logDate),
       steps = Value(steps),
       sensorTotal = Value(sensorTotal),
       source = Value(source);
  static Insertable<StepLog> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<int>? loggedAt,
    Expression<String>? logDate,
    Expression<int>? steps,
    Expression<int>? sensorTotal,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (logDate != null) 'log_date': logDate,
      if (steps != null) 'steps': steps,
      if (sensorTotal != null) 'sensor_total': sensorTotal,
      if (source != null) 'source': source,
    });
  }

  StepLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<int>? loggedAt,
    Value<String>? logDate,
    Value<int>? steps,
    Value<int>? sensorTotal,
    Value<String>? source,
  }) {
    return StepLogsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      loggedAt: loggedAt ?? this.loggedAt,
      logDate: logDate ?? this.logDate,
      steps: steps ?? this.steps,
      sensorTotal: sensorTotal ?? this.sensorTotal,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<int>(loggedAt.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<String>(logDate.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (sensorTotal.present) {
      map['sensor_total'] = Variable<int>(sensorTotal.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepLogsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('logDate: $logDate, ')
          ..write('steps: $steps, ')
          ..write('sensorTotal: $sensorTotal, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $DailySummariesTable extends DailySummaries
    with TableInfo<$DailySummariesTable, DailySummary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailySummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_profile (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _summaryDateMeta = const VerificationMeta(
    'summaryDate',
  );
  @override
  late final GeneratedColumn<String> summaryDate = GeneratedColumn<String>(
    'summary_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalStepsMeta = const VerificationMeta(
    'totalSteps',
  );
  @override
  late final GeneratedColumn<int> totalSteps = GeneratedColumn<int>(
    'total_steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetStepsMeta = const VerificationMeta(
    'targetSteps',
  );
  @override
  late final GeneratedColumn<int> targetSteps = GeneratedColumn<int>(
    'target_steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    summaryDate,
    totalSteps,
    targetSteps,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_summaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailySummary> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('summary_date')) {
      context.handle(
        _summaryDateMeta,
        summaryDate.isAcceptableOrUnknown(
          data['summary_date']!,
          _summaryDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_summaryDateMeta);
    }
    if (data.containsKey('total_steps')) {
      context.handle(
        _totalStepsMeta,
        totalSteps.isAcceptableOrUnknown(data['total_steps']!, _totalStepsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalStepsMeta);
    }
    if (data.containsKey('target_steps')) {
      context.handle(
        _targetStepsMeta,
        targetSteps.isAcceptableOrUnknown(
          data['target_steps']!,
          _targetStepsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetStepsMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, summaryDate};
  @override
  DailySummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailySummary(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      summaryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_date'],
      )!,
      totalSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_steps'],
      )!,
      targetSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_steps'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DailySummariesTable createAlias(String alias) {
    return $DailySummariesTable(attachedDatabase, alias);
  }
}

class DailySummary extends DataClass implements Insertable<DailySummary> {
  final int profileId;
  final String summaryDate;
  final int totalSteps;
  final int targetSteps;
  final int updatedAt;
  const DailySummary({
    required this.profileId,
    required this.summaryDate,
    required this.totalSteps,
    required this.targetSteps,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['summary_date'] = Variable<String>(summaryDate);
    map['total_steps'] = Variable<int>(totalSteps);
    map['target_steps'] = Variable<int>(targetSteps);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DailySummariesCompanion toCompanion(bool nullToAbsent) {
    return DailySummariesCompanion(
      profileId: Value(profileId),
      summaryDate: Value(summaryDate),
      totalSteps: Value(totalSteps),
      targetSteps: Value(targetSteps),
      updatedAt: Value(updatedAt),
    );
  }

  factory DailySummary.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailySummary(
      profileId: serializer.fromJson<int>(json['profileId']),
      summaryDate: serializer.fromJson<String>(json['summaryDate']),
      totalSteps: serializer.fromJson<int>(json['totalSteps']),
      targetSteps: serializer.fromJson<int>(json['targetSteps']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'summaryDate': serializer.toJson<String>(summaryDate),
      'totalSteps': serializer.toJson<int>(totalSteps),
      'targetSteps': serializer.toJson<int>(targetSteps),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DailySummary copyWith({
    int? profileId,
    String? summaryDate,
    int? totalSteps,
    int? targetSteps,
    int? updatedAt,
  }) => DailySummary(
    profileId: profileId ?? this.profileId,
    summaryDate: summaryDate ?? this.summaryDate,
    totalSteps: totalSteps ?? this.totalSteps,
    targetSteps: targetSteps ?? this.targetSteps,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DailySummary copyWithCompanion(DailySummariesCompanion data) {
    return DailySummary(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      summaryDate: data.summaryDate.present
          ? data.summaryDate.value
          : this.summaryDate,
      totalSteps: data.totalSteps.present
          ? data.totalSteps.value
          : this.totalSteps,
      targetSteps: data.targetSteps.present
          ? data.targetSteps.value
          : this.targetSteps,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailySummary(')
          ..write('profileId: $profileId, ')
          ..write('summaryDate: $summaryDate, ')
          ..write('totalSteps: $totalSteps, ')
          ..write('targetSteps: $targetSteps, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(profileId, summaryDate, totalSteps, targetSteps, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailySummary &&
          other.profileId == this.profileId &&
          other.summaryDate == this.summaryDate &&
          other.totalSteps == this.totalSteps &&
          other.targetSteps == this.targetSteps &&
          other.updatedAt == this.updatedAt);
}

class DailySummariesCompanion extends UpdateCompanion<DailySummary> {
  final Value<int> profileId;
  final Value<String> summaryDate;
  final Value<int> totalSteps;
  final Value<int> targetSteps;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DailySummariesCompanion({
    this.profileId = const Value.absent(),
    this.summaryDate = const Value.absent(),
    this.totalSteps = const Value.absent(),
    this.targetSteps = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailySummariesCompanion.insert({
    required int profileId,
    required String summaryDate,
    required int totalSteps,
    required int targetSteps,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       summaryDate = Value(summaryDate),
       totalSteps = Value(totalSteps),
       targetSteps = Value(targetSteps),
       updatedAt = Value(updatedAt);
  static Insertable<DailySummary> custom({
    Expression<int>? profileId,
    Expression<String>? summaryDate,
    Expression<int>? totalSteps,
    Expression<int>? targetSteps,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (summaryDate != null) 'summary_date': summaryDate,
      if (totalSteps != null) 'total_steps': totalSteps,
      if (targetSteps != null) 'target_steps': targetSteps,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailySummariesCompanion copyWith({
    Value<int>? profileId,
    Value<String>? summaryDate,
    Value<int>? totalSteps,
    Value<int>? targetSteps,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DailySummariesCompanion(
      profileId: profileId ?? this.profileId,
      summaryDate: summaryDate ?? this.summaryDate,
      totalSteps: totalSteps ?? this.totalSteps,
      targetSteps: targetSteps ?? this.targetSteps,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (summaryDate.present) {
      map['summary_date'] = Variable<String>(summaryDate.value);
    }
    if (totalSteps.present) {
      map['total_steps'] = Variable<int>(totalSteps.value);
    }
    if (targetSteps.present) {
      map['target_steps'] = Variable<int>(targetSteps.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailySummariesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('summaryDate: $summaryDate, ')
          ..write('totalSteps: $totalSteps, ')
          ..write('targetSteps: $targetSteps, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfileTable userProfile = $UserProfileTable(this);
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  late final $ReminderSettingsTable reminderSettings = $ReminderSettingsTable(
    this,
  );
  late final $TrackerStateTable trackerState = $TrackerStateTable(this);
  late final $StepLogsTable stepLogs = $StepLogsTable(this);
  late final $DailySummariesTable dailySummaries = $DailySummariesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfile,
    userSettings,
    reminderSettings,
    trackerState,
    stepLogs,
    dailySummaries,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'user_profile',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('user_settings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'user_profile',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminder_settings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'user_profile',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tracker_state', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'user_profile',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('step_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'user_profile',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('daily_summaries', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UserProfileTableCreateCompanionBuilder =
    UserProfileCompanion Function({
      Value<int> id,
      required String nickname,
      required int age,
      required String gender,
      required double heightCm,
      required double weightKg,
      Value<int> dailyStepTarget,
      Value<int> dailyCalorieTarget,
      required int createdAt,
      required int updatedAt,
    });
typedef $$UserProfileTableUpdateCompanionBuilder =
    UserProfileCompanion Function({
      Value<int> id,
      Value<String> nickname,
      Value<int> age,
      Value<String> gender,
      Value<double> heightCm,
      Value<double> weightKg,
      Value<int> dailyStepTarget,
      Value<int> dailyCalorieTarget,
      Value<int> createdAt,
      Value<int> updatedAt,
    });

final class $$UserProfileTableReferences
    extends BaseReferences<_$AppDatabase, $UserProfileTable, UserProfileData> {
  $$UserProfileTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserSettingsTable, List<UserSetting>>
  _userSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userSettings,
    aliasName: 'user_profile__id__user_settings__profile_id',
  );

  $$UserSettingsTableProcessedTableManager get userSettingsRefs {
    final manager = $$UserSettingsTableTableManager(
      $_db,
      $_db.userSettings,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_userSettingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReminderSettingsTable, List<ReminderSetting>>
  _reminderSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminderSettings,
    aliasName: 'user_profile__id__reminder_settings__profile_id',
  );

  $$ReminderSettingsTableProcessedTableManager get reminderSettingsRefs {
    final manager = $$ReminderSettingsTableTableManager(
      $_db,
      $_db.reminderSettings,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderSettingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrackerStateTable, List<TrackerStateData>>
  _trackerStateRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trackerState,
    aliasName: 'user_profile__id__tracker_state__profile_id',
  );

  $$TrackerStateTableProcessedTableManager get trackerStateRefs {
    final manager = $$TrackerStateTableTableManager(
      $_db,
      $_db.trackerState,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackerStateRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StepLogsTable, List<StepLog>> _stepLogsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.stepLogs,
    aliasName: 'user_profile__id__step_logs__profile_id',
  );

  $$StepLogsTableProcessedTableManager get stepLogsRefs {
    final manager = $$StepLogsTableTableManager(
      $_db,
      $_db.stepLogs,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stepLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DailySummariesTable, List<DailySummary>>
  _dailySummariesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dailySummaries,
    aliasName: 'user_profile__id__daily_summaries__profile_id',
  );

  $$DailySummariesTableProcessedTableManager get dailySummariesRefs {
    final manager = $$DailySummariesTableTableManager(
      $_db,
      $_db.dailySummaries,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dailySummariesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UserProfileTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfileTable> {
  $$UserProfileTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyStepTarget => $composableBuilder(
    column: $table.dailyStepTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyCalorieTarget => $composableBuilder(
    column: $table.dailyCalorieTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userSettingsRefs(
    Expression<bool> Function($$UserSettingsTableFilterComposer f) f,
  ) {
    final $$UserSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userSettings,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserSettingsTableFilterComposer(
            $db: $db,
            $table: $db.userSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reminderSettingsRefs(
    Expression<bool> Function($$ReminderSettingsTableFilterComposer f) f,
  ) {
    final $$ReminderSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderSettings,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderSettingsTableFilterComposer(
            $db: $db,
            $table: $db.reminderSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trackerStateRefs(
    Expression<bool> Function($$TrackerStateTableFilterComposer f) f,
  ) {
    final $$TrackerStateTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackerState,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackerStateTableFilterComposer(
            $db: $db,
            $table: $db.trackerState,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stepLogsRefs(
    Expression<bool> Function($$StepLogsTableFilterComposer f) f,
  ) {
    final $$StepLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stepLogs,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StepLogsTableFilterComposer(
            $db: $db,
            $table: $db.stepLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dailySummariesRefs(
    Expression<bool> Function($$DailySummariesTableFilterComposer f) f,
  ) {
    final $$DailySummariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailySummaries,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailySummariesTableFilterComposer(
            $db: $db,
            $table: $db.dailySummaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserProfileTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfileTable> {
  $$UserProfileTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyStepTarget => $composableBuilder(
    column: $table.dailyStepTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyCalorieTarget => $composableBuilder(
    column: $table.dailyCalorieTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfileTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfileTable> {
  $$UserProfileTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get dailyStepTarget => $composableBuilder(
    column: $table.dailyStepTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyCalorieTarget => $composableBuilder(
    column: $table.dailyCalorieTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> userSettingsRefs<T extends Object>(
    Expression<T> Function($$UserSettingsTableAnnotationComposer a) f,
  ) {
    final $$UserSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userSettings,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.userSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reminderSettingsRefs<T extends Object>(
    Expression<T> Function($$ReminderSettingsTableAnnotationComposer a) f,
  ) {
    final $$ReminderSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderSettings,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.reminderSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trackerStateRefs<T extends Object>(
    Expression<T> Function($$TrackerStateTableAnnotationComposer a) f,
  ) {
    final $$TrackerStateTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackerState,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackerStateTableAnnotationComposer(
            $db: $db,
            $table: $db.trackerState,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stepLogsRefs<T extends Object>(
    Expression<T> Function($$StepLogsTableAnnotationComposer a) f,
  ) {
    final $$StepLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stepLogs,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StepLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.stepLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dailySummariesRefs<T extends Object>(
    Expression<T> Function($$DailySummariesTableAnnotationComposer a) f,
  ) {
    final $$DailySummariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailySummaries,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailySummariesTableAnnotationComposer(
            $db: $db,
            $table: $db.dailySummaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserProfileTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfileTable,
          UserProfileData,
          $$UserProfileTableFilterComposer,
          $$UserProfileTableOrderingComposer,
          $$UserProfileTableAnnotationComposer,
          $$UserProfileTableCreateCompanionBuilder,
          $$UserProfileTableUpdateCompanionBuilder,
          (UserProfileData, $$UserProfileTableReferences),
          UserProfileData,
          PrefetchHooks Function({
            bool userSettingsRefs,
            bool reminderSettingsRefs,
            bool trackerStateRefs,
            bool stepLogsRefs,
            bool dailySummariesRefs,
          })
        > {
  $$UserProfileTableTableManager(_$AppDatabase db, $UserProfileTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfileTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfileTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfileTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<int> age = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<double> heightCm = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<int> dailyStepTarget = const Value.absent(),
                Value<int> dailyCalorieTarget = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => UserProfileCompanion(
                id: id,
                nickname: nickname,
                age: age,
                gender: gender,
                heightCm: heightCm,
                weightKg: weightKg,
                dailyStepTarget: dailyStepTarget,
                dailyCalorieTarget: dailyCalorieTarget,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nickname,
                required int age,
                required String gender,
                required double heightCm,
                required double weightKg,
                Value<int> dailyStepTarget = const Value.absent(),
                Value<int> dailyCalorieTarget = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => UserProfileCompanion.insert(
                id: id,
                nickname: nickname,
                age: age,
                gender: gender,
                heightCm: heightCm,
                weightKg: weightKg,
                dailyStepTarget: dailyStepTarget,
                dailyCalorieTarget: dailyCalorieTarget,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfileTable, UserProfileData>(table),
                  $$UserProfileTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userSettingsRefs = false,
                reminderSettingsRefs = false,
                trackerStateRefs = false,
                stepLogsRefs = false,
                dailySummariesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (userSettingsRefs) db.userSettings,
                    if (reminderSettingsRefs) db.reminderSettings,
                    if (trackerStateRefs) db.trackerState,
                    if (stepLogsRefs) db.stepLogs,
                    if (dailySummariesRefs) db.dailySummaries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (userSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserProfileData,
                          $UserProfileTable,
                          UserSetting,
                          $UserSettingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserProfileTableReferences
                              ._userSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserProfileTableReferences(
                                db,
                                table,
                                p0,
                              ).userSettingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (reminderSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserProfileData,
                          $UserProfileTable,
                          ReminderSetting,
                          $ReminderSettingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserProfileTableReferences
                              ._reminderSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserProfileTableReferences(
                                db,
                                table,
                                p0,
                              ).reminderSettingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (trackerStateRefs)
                        await $_getPrefetchedDataByColumns<
                          UserProfileData,
                          $UserProfileTable,
                          TrackerStateData,
                          $TrackerStateTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserProfileTableReferences
                              ._trackerStateRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserProfileTableReferences(
                                db,
                                table,
                                p0,
                              ).trackerStateRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (stepLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserProfileData,
                          $UserProfileTable,
                          StepLog,
                          $StepLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserProfileTableReferences
                              ._stepLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserProfileTableReferences(
                                db,
                                table,
                                p0,
                              ).stepLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (dailySummariesRefs)
                        await $_getPrefetchedDataByColumns<
                          UserProfileData,
                          $UserProfileTable,
                          DailySummary,
                          $DailySummariesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserProfileTableReferences
                              ._dailySummariesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserProfileTableReferences(
                                db,
                                table,
                                p0,
                              ).dailySummariesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UserProfileTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfileTable,
      UserProfileData,
      $$UserProfileTableFilterComposer,
      $$UserProfileTableOrderingComposer,
      $$UserProfileTableAnnotationComposer,
      $$UserProfileTableCreateCompanionBuilder,
      $$UserProfileTableUpdateCompanionBuilder,
      (UserProfileData, $$UserProfileTableReferences),
      UserProfileData,
      PrefetchHooks Function({
        bool userSettingsRefs,
        bool reminderSettingsRefs,
        bool trackerStateRefs,
        bool stepLogsRefs,
        bool dailySummariesRefs,
      })
    >;
typedef $$UserSettingsTableCreateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<int> profileId,
      Value<bool> aiConsentGiven,
      Value<int?> aiConsentAt,
      Value<bool> weeklySummaryEnabled,
      Value<String> weeklySummaryTime,
      Value<bool> bellHintSeen,
      required int updatedAt,
    });
typedef $$UserSettingsTableUpdateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<int> profileId,
      Value<bool> aiConsentGiven,
      Value<int?> aiConsentAt,
      Value<bool> weeklySummaryEnabled,
      Value<String> weeklySummaryTime,
      Value<bool> bellHintSeen,
      Value<int> updatedAt,
    });

final class $$UserSettingsTableReferences
    extends BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting> {
  $$UserSettingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserProfileTable _profileIdTable(_$AppDatabase db) =>
      db.userProfile.createAlias('user_settings__profile_id__user_profile__id');

  $$UserProfileTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$UserProfileTableTableManager(
      $_db,
      $_db.userProfile,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get aiConsentGiven => $composableBuilder(
    column: $table.aiConsentGiven,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get aiConsentAt => $composableBuilder(
    column: $table.aiConsentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weeklySummaryEnabled => $composableBuilder(
    column: $table.weeklySummaryEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weeklySummaryTime => $composableBuilder(
    column: $table.weeklySummaryTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bellHintSeen => $composableBuilder(
    column: $table.bellHintSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UserProfileTableFilterComposer get profileId {
    final $$UserProfileTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableFilterComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get aiConsentGiven => $composableBuilder(
    column: $table.aiConsentGiven,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get aiConsentAt => $composableBuilder(
    column: $table.aiConsentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weeklySummaryEnabled => $composableBuilder(
    column: $table.weeklySummaryEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weeklySummaryTime => $composableBuilder(
    column: $table.weeklySummaryTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bellHintSeen => $composableBuilder(
    column: $table.bellHintSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserProfileTableOrderingComposer get profileId {
    final $$UserProfileTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableOrderingComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get aiConsentGiven => $composableBuilder(
    column: $table.aiConsentGiven,
    builder: (column) => column,
  );

  GeneratedColumn<int> get aiConsentAt => $composableBuilder(
    column: $table.aiConsentAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get weeklySummaryEnabled => $composableBuilder(
    column: $table.weeklySummaryEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weeklySummaryTime => $composableBuilder(
    column: $table.weeklySummaryTime,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get bellHintSeen => $composableBuilder(
    column: $table.bellHintSeen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$UserProfileTableAnnotationComposer get profileId {
    final $$UserProfileTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsTable,
          UserSetting,
          $$UserSettingsTableFilterComposer,
          $$UserSettingsTableOrderingComposer,
          $$UserSettingsTableAnnotationComposer,
          $$UserSettingsTableCreateCompanionBuilder,
          $$UserSettingsTableUpdateCompanionBuilder,
          (UserSetting, $$UserSettingsTableReferences),
          UserSetting,
          PrefetchHooks Function({bool profileId})
        > {
  $$UserSettingsTableTableManager(_$AppDatabase db, $UserSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<bool> aiConsentGiven = const Value.absent(),
                Value<int?> aiConsentAt = const Value.absent(),
                Value<bool> weeklySummaryEnabled = const Value.absent(),
                Value<String> weeklySummaryTime = const Value.absent(),
                Value<bool> bellHintSeen = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => UserSettingsCompanion(
                profileId: profileId,
                aiConsentGiven: aiConsentGiven,
                aiConsentAt: aiConsentAt,
                weeklySummaryEnabled: weeklySummaryEnabled,
                weeklySummaryTime: weeklySummaryTime,
                bellHintSeen: bellHintSeen,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<bool> aiConsentGiven = const Value.absent(),
                Value<int?> aiConsentAt = const Value.absent(),
                Value<bool> weeklySummaryEnabled = const Value.absent(),
                Value<String> weeklySummaryTime = const Value.absent(),
                Value<bool> bellHintSeen = const Value.absent(),
                required int updatedAt,
              }) => UserSettingsCompanion.insert(
                profileId: profileId,
                aiConsentGiven: aiConsentGiven,
                aiConsentAt: aiConsentAt,
                weeklySummaryEnabled: weeklySummaryEnabled,
                weeklySummaryTime: weeklySummaryTime,
                bellHintSeen: bellHintSeen,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserSettingsTable, UserSetting>(table),
                  $$UserSettingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$UserSettingsTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$UserSettingsTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsTable,
      UserSetting,
      $$UserSettingsTableFilterComposer,
      $$UserSettingsTableOrderingComposer,
      $$UserSettingsTableAnnotationComposer,
      $$UserSettingsTableCreateCompanionBuilder,
      $$UserSettingsTableUpdateCompanionBuilder,
      (UserSetting, $$UserSettingsTableReferences),
      UserSetting,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$ReminderSettingsTableCreateCompanionBuilder =
    ReminderSettingsCompanion Function({
      Value<int> profileId,
      Value<bool> reminderEnabled,
      Value<int> idleIntervalMinutes,
      Value<bool> activeWindowEnabled,
      required String activeStart,
      required String activeEnd,
      required int updatedAt,
    });
typedef $$ReminderSettingsTableUpdateCompanionBuilder =
    ReminderSettingsCompanion Function({
      Value<int> profileId,
      Value<bool> reminderEnabled,
      Value<int> idleIntervalMinutes,
      Value<bool> activeWindowEnabled,
      Value<String> activeStart,
      Value<String> activeEnd,
      Value<int> updatedAt,
    });

final class $$ReminderSettingsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ReminderSettingsTable, ReminderSetting> {
  $$ReminderSettingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UserProfileTable _profileIdTable(_$AppDatabase db) => db.userProfile
      .createAlias('reminder_settings__profile_id__user_profile__id');

  $$UserProfileTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$UserProfileTableTableManager(
      $_db,
      $_db.userProfile,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReminderSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $ReminderSettingsTable> {
  $$ReminderSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get idleIntervalMinutes => $composableBuilder(
    column: $table.idleIntervalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activeWindowEnabled => $composableBuilder(
    column: $table.activeWindowEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeStart => $composableBuilder(
    column: $table.activeStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeEnd => $composableBuilder(
    column: $table.activeEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UserProfileTableFilterComposer get profileId {
    final $$UserProfileTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableFilterComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminderSettingsTable> {
  $$ReminderSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get idleIntervalMinutes => $composableBuilder(
    column: $table.idleIntervalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activeWindowEnabled => $composableBuilder(
    column: $table.activeWindowEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeStart => $composableBuilder(
    column: $table.activeStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeEnd => $composableBuilder(
    column: $table.activeEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserProfileTableOrderingComposer get profileId {
    final $$UserProfileTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableOrderingComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminderSettingsTable> {
  $$ReminderSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get idleIntervalMinutes => $composableBuilder(
    column: $table.idleIntervalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get activeWindowEnabled => $composableBuilder(
    column: $table.activeWindowEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeStart => $composableBuilder(
    column: $table.activeStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeEnd =>
      $composableBuilder(column: $table.activeEnd, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$UserProfileTableAnnotationComposer get profileId {
    final $$UserProfileTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReminderSettingsTable,
          ReminderSetting,
          $$ReminderSettingsTableFilterComposer,
          $$ReminderSettingsTableOrderingComposer,
          $$ReminderSettingsTableAnnotationComposer,
          $$ReminderSettingsTableCreateCompanionBuilder,
          $$ReminderSettingsTableUpdateCompanionBuilder,
          (ReminderSetting, $$ReminderSettingsTableReferences),
          ReminderSetting,
          PrefetchHooks Function({bool profileId})
        > {
  $$ReminderSettingsTableTableManager(
    _$AppDatabase db,
    $ReminderSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> idleIntervalMinutes = const Value.absent(),
                Value<bool> activeWindowEnabled = const Value.absent(),
                Value<String> activeStart = const Value.absent(),
                Value<String> activeEnd = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => ReminderSettingsCompanion(
                profileId: profileId,
                reminderEnabled: reminderEnabled,
                idleIntervalMinutes: idleIntervalMinutes,
                activeWindowEnabled: activeWindowEnabled,
                activeStart: activeStart,
                activeEnd: activeEnd,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> idleIntervalMinutes = const Value.absent(),
                Value<bool> activeWindowEnabled = const Value.absent(),
                required String activeStart,
                required String activeEnd,
                required int updatedAt,
              }) => ReminderSettingsCompanion.insert(
                profileId: profileId,
                reminderEnabled: reminderEnabled,
                idleIntervalMinutes: idleIntervalMinutes,
                activeWindowEnabled: activeWindowEnabled,
                activeStart: activeStart,
                activeEnd: activeEnd,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminderSettingsTable, ReminderSetting>(table),
                  $$ReminderSettingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$ReminderSettingsTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$ReminderSettingsTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReminderSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReminderSettingsTable,
      ReminderSetting,
      $$ReminderSettingsTableFilterComposer,
      $$ReminderSettingsTableOrderingComposer,
      $$ReminderSettingsTableAnnotationComposer,
      $$ReminderSettingsTableCreateCompanionBuilder,
      $$ReminderSettingsTableUpdateCompanionBuilder,
      (ReminderSetting, $$ReminderSettingsTableReferences),
      ReminderSetting,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$TrackerStateTableCreateCompanionBuilder =
    TrackerStateCompanion Function({
      Value<int> profileId,
      Value<int?> lastSensorTotal,
      Value<int?> lastReadAt,
      required int updatedAt,
    });
typedef $$TrackerStateTableUpdateCompanionBuilder =
    TrackerStateCompanion Function({
      Value<int> profileId,
      Value<int?> lastSensorTotal,
      Value<int?> lastReadAt,
      Value<int> updatedAt,
    });

final class $$TrackerStateTableReferences
    extends
        BaseReferences<_$AppDatabase, $TrackerStateTable, TrackerStateData> {
  $$TrackerStateTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserProfileTable _profileIdTable(_$AppDatabase db) =>
      db.userProfile.createAlias('tracker_state__profile_id__user_profile__id');

  $$UserProfileTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$UserProfileTableTableManager(
      $_db,
      $_db.userProfile,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrackerStateTableFilterComposer
    extends Composer<_$AppDatabase, $TrackerStateTable> {
  $$TrackerStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get lastSensorTotal => $composableBuilder(
    column: $table.lastSensorTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UserProfileTableFilterComposer get profileId {
    final $$UserProfileTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableFilterComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackerStateTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackerStateTable> {
  $$TrackerStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get lastSensorTotal => $composableBuilder(
    column: $table.lastSensorTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserProfileTableOrderingComposer get profileId {
    final $$UserProfileTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableOrderingComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackerStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackerStateTable> {
  $$TrackerStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get lastSensorTotal => $composableBuilder(
    column: $table.lastSensorTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$UserProfileTableAnnotationComposer get profileId {
    final $$UserProfileTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackerStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackerStateTable,
          TrackerStateData,
          $$TrackerStateTableFilterComposer,
          $$TrackerStateTableOrderingComposer,
          $$TrackerStateTableAnnotationComposer,
          $$TrackerStateTableCreateCompanionBuilder,
          $$TrackerStateTableUpdateCompanionBuilder,
          (TrackerStateData, $$TrackerStateTableReferences),
          TrackerStateData,
          PrefetchHooks Function({bool profileId})
        > {
  $$TrackerStateTableTableManager(_$AppDatabase db, $TrackerStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackerStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackerStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackerStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<int?> lastSensorTotal = const Value.absent(),
                Value<int?> lastReadAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => TrackerStateCompanion(
                profileId: profileId,
                lastSensorTotal: lastSensorTotal,
                lastReadAt: lastReadAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<int?> lastSensorTotal = const Value.absent(),
                Value<int?> lastReadAt = const Value.absent(),
                required int updatedAt,
              }) => TrackerStateCompanion.insert(
                profileId: profileId,
                lastSensorTotal: lastSensorTotal,
                lastReadAt: lastReadAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackerStateTable, TrackerStateData>(table),
                  $$TrackerStateTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$TrackerStateTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$TrackerStateTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TrackerStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackerStateTable,
      TrackerStateData,
      $$TrackerStateTableFilterComposer,
      $$TrackerStateTableOrderingComposer,
      $$TrackerStateTableAnnotationComposer,
      $$TrackerStateTableCreateCompanionBuilder,
      $$TrackerStateTableUpdateCompanionBuilder,
      (TrackerStateData, $$TrackerStateTableReferences),
      TrackerStateData,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$StepLogsTableCreateCompanionBuilder = StepLogsCompanion Function({
  Value<int> id,
  required int profileId,
  required int loggedAt,
  required String logDate,
  required int steps,
  required int sensorTotal,
  required String source,
});
typedef $$StepLogsTableUpdateCompanionBuilder = StepLogsCompanion Function({
  Value<int> id,
  Value<int> profileId,
  Value<int> loggedAt,
  Value<String> logDate,
  Value<int> steps,
  Value<int> sensorTotal,
  Value<String> source,
});

final class $$StepLogsTableReferences
    extends BaseReferences<_$AppDatabase, $StepLogsTable, StepLog> {
  $$StepLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserProfileTable _profileIdTable(_$AppDatabase db) =>
      db.userProfile.createAlias('step_logs__profile_id__user_profile__id');

  $$UserProfileTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$UserProfileTableTableManager(
      $_db,
      $_db.userProfile,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StepLogsTableFilterComposer
    extends Composer<_$AppDatabase, $StepLogsTable> {
  $$StepLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sensorTotal => $composableBuilder(
    column: $table.sensorTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$UserProfileTableFilterComposer get profileId {
    final $$UserProfileTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableFilterComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StepLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $StepLogsTable> {
  $$StepLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sensorTotal => $composableBuilder(
    column: $table.sensorTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserProfileTableOrderingComposer get profileId {
    final $$UserProfileTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableOrderingComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StepLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StepLogsTable> {
  $$StepLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<int> get sensorTotal => $composableBuilder(
    column: $table.sensorTotal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$UserProfileTableAnnotationComposer get profileId {
    final $$UserProfileTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StepLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StepLogsTable,
          StepLog,
          $$StepLogsTableFilterComposer,
          $$StepLogsTableOrderingComposer,
          $$StepLogsTableAnnotationComposer,
          $$StepLogsTableCreateCompanionBuilder,
          $$StepLogsTableUpdateCompanionBuilder,
          (StepLog, $$StepLogsTableReferences),
          StepLog,
          PrefetchHooks Function({bool profileId})
        > {
  $$StepLogsTableTableManager(_$AppDatabase db, $StepLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StepLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StepLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StepLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<int> loggedAt = const Value.absent(),
                Value<String> logDate = const Value.absent(),
                Value<int> steps = const Value.absent(),
                Value<int> sensorTotal = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => StepLogsCompanion(
                id: id,
                profileId: profileId,
                loggedAt: loggedAt,
                logDate: logDate,
                steps: steps,
                sensorTotal: sensorTotal,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int profileId,
                required int loggedAt,
                required String logDate,
                required int steps,
                required int sensorTotal,
                required String source,
              }) => StepLogsCompanion.insert(
                id: id,
                profileId: profileId,
                loggedAt: loggedAt,
                logDate: logDate,
                steps: steps,
                sensorTotal: sensorTotal,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StepLogsTable, StepLog>(table),
                  $$StepLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$StepLogsTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$StepLogsTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StepLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StepLogsTable,
      StepLog,
      $$StepLogsTableFilterComposer,
      $$StepLogsTableOrderingComposer,
      $$StepLogsTableAnnotationComposer,
      $$StepLogsTableCreateCompanionBuilder,
      $$StepLogsTableUpdateCompanionBuilder,
      (StepLog, $$StepLogsTableReferences),
      StepLog,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$DailySummariesTableCreateCompanionBuilder =
    DailySummariesCompanion Function({
      required int profileId,
      required String summaryDate,
      required int totalSteps,
      required int targetSteps,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$DailySummariesTableUpdateCompanionBuilder =
    DailySummariesCompanion Function({
      Value<int> profileId,
      Value<String> summaryDate,
      Value<int> totalSteps,
      Value<int> targetSteps,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$DailySummariesTableReferences
    extends BaseReferences<_$AppDatabase, $DailySummariesTable, DailySummary> {
  $$DailySummariesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UserProfileTable _profileIdTable(_$AppDatabase db) => db.userProfile
      .createAlias('daily_summaries__profile_id__user_profile__id');

  $$UserProfileTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$UserProfileTableTableManager(
      $_db,
      $_db.userProfile,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DailySummariesTableFilterComposer
    extends Composer<_$AppDatabase, $DailySummariesTable> {
  $$DailySummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get summaryDate => $composableBuilder(
    column: $table.summaryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSteps => $composableBuilder(
    column: $table.totalSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSteps => $composableBuilder(
    column: $table.targetSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UserProfileTableFilterComposer get profileId {
    final $$UserProfileTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableFilterComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailySummariesTableOrderingComposer
    extends Composer<_$AppDatabase, $DailySummariesTable> {
  $$DailySummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get summaryDate => $composableBuilder(
    column: $table.summaryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSteps => $composableBuilder(
    column: $table.totalSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSteps => $composableBuilder(
    column: $table.targetSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserProfileTableOrderingComposer get profileId {
    final $$UserProfileTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableOrderingComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailySummariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailySummariesTable> {
  $$DailySummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get summaryDate => $composableBuilder(
    column: $table.summaryDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSteps => $composableBuilder(
    column: $table.totalSteps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetSteps => $composableBuilder(
    column: $table.targetSteps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$UserProfileTableAnnotationComposer get profileId {
    final $$UserProfileTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailySummariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailySummariesTable,
          DailySummary,
          $$DailySummariesTableFilterComposer,
          $$DailySummariesTableOrderingComposer,
          $$DailySummariesTableAnnotationComposer,
          $$DailySummariesTableCreateCompanionBuilder,
          $$DailySummariesTableUpdateCompanionBuilder,
          (DailySummary, $$DailySummariesTableReferences),
          DailySummary,
          PrefetchHooks Function({bool profileId})
        > {
  $$DailySummariesTableTableManager(
    _$AppDatabase db,
    $DailySummariesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailySummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailySummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailySummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<String> summaryDate = const Value.absent(),
                Value<int> totalSteps = const Value.absent(),
                Value<int> targetSteps = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailySummariesCompanion(
                profileId: profileId,
                summaryDate: summaryDate,
                totalSteps: totalSteps,
                targetSteps: targetSteps,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int profileId,
                required String summaryDate,
                required int totalSteps,
                required int targetSteps,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DailySummariesCompanion.insert(
                profileId: profileId,
                summaryDate: summaryDate,
                totalSteps: totalSteps,
                targetSteps: targetSteps,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailySummariesTable, DailySummary>(table),
                  $$DailySummariesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$DailySummariesTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$DailySummariesTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DailySummariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailySummariesTable,
      DailySummary,
      $$DailySummariesTableFilterComposer,
      $$DailySummariesTableOrderingComposer,
      $$DailySummariesTableAnnotationComposer,
      $$DailySummariesTableCreateCompanionBuilder,
      $$DailySummariesTableUpdateCompanionBuilder,
      (DailySummary, $$DailySummariesTableReferences),
      DailySummary,
      PrefetchHooks Function({bool profileId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfileTableTableManager get userProfile =>
      $$UserProfileTableTableManager(_db, _db.userProfile);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
  $$ReminderSettingsTableTableManager get reminderSettings =>
      $$ReminderSettingsTableTableManager(_db, _db.reminderSettings);
  $$TrackerStateTableTableManager get trackerState =>
      $$TrackerStateTableTableManager(_db, _db.trackerState);
  $$StepLogsTableTableManager get stepLogs =>
      $$StepLogsTableTableManager(_db, _db.stepLogs);
  $$DailySummariesTableTableManager get dailySummaries =>
      $$DailySummariesTableTableManager(_db, _db.dailySummaries);
}
