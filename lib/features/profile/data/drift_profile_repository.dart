import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/profile.dart';
import '../domain/profile_repository.dart';

class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository(this._db);

  final AppDatabase _db;

  static const _pid = AppDatabase.profileId;

  @override
  Stream<bool> watchHasProfile() =>
      _db.select(_db.userProfile).watch().map((rows) => rows.isNotEmpty);

  @override
  Stream<Profile?> watchProfile() {
    return (_db.select(_db.userProfile)..where((t) => t.id.equals(_pid)))
        .watchSingleOrNull()
        .map((r) => r == null
            ? null
            : Profile(
                nickname: r.nickname,
                gender: Gender.fromDb(r.gender),
                age: r.age,
                heightCm: r.heightCm,
                weightKg: r.weightKg,
                dailyStepTarget: r.dailyStepTarget,
                dailyCalorieTarget: r.dailyCalorieTarget,
                createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt),
              ));
  }

  @override
  Future<void> createProfile(
    Profile profile, {
    required String activeStart,
    required String activeEnd,
    required DateTime now,
  }) {
    final nowMs = now.millisecondsSinceEpoch;

    return _db.transaction(() async {
      await _db.into(_db.userProfile).insert(UserProfileCompanion.insert(
            id: Value(_pid),
            nickname: profile.nickname,
            age: profile.age,
            gender: profile.gender.dbValue,
            heightCm: profile.heightCm,
            weightKg: profile.weightKg,
            dailyStepTarget: Value(profile.dailyStepTarget),
            dailyCalorieTarget: Value(profile.dailyCalorieTarget),
            createdAt: nowMs,
            updatedAt: nowMs,
          ));

      await _db.into(_db.userSettings).insert(
            UserSettingsCompanion.insert(
              profileId: Value(_pid),
              updatedAt: nowMs,
            ),
          );

      await _db.into(_db.reminderSettings).insert(
            ReminderSettingsCompanion.insert(
              profileId: Value(_pid),
              activeStart: activeStart,
              activeEnd: activeEnd,
              updatedAt: nowMs,
            ),
          );

      // lastSensorTotal null: pembacaan sensor berikutnya menjadi baseline.
      await _db.into(_db.trackerState).insert(
            TrackerStateCompanion.insert(
              profileId: Value(_pid),
              updatedAt: nowMs,
            ),
          );
    });
  }
}
