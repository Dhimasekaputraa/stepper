import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/tracker_repository.dart';

class DriftTrackerRepository implements TrackerRepository {
  DriftTrackerRepository(this._db);

  final AppDatabase _db;

  static const _pid = AppDatabase.profileId;

  @override
  Future<TrackerSnapshot?> getState() async {
    final row = await (_db.select(_db.trackerState)
          ..where((t) => t.profileId.equals(_pid)))
        .getSingleOrNull();
    if (row == null) return null;
    return TrackerSnapshot(lastSensorTotal: row.lastSensorTotal);
  }

  @override
  Future<void> saveReading({
    required int sensorTotal,
    required int delta,
    required DateTime at,
    required String logDate,
    required String source,
  }) {
    final nowMs = at.millisecondsSinceEpoch;

    return _db.transaction(() async {
      await (_db.update(_db.trackerState)
            ..where((t) => t.profileId.equals(_pid)))
          .write(TrackerStateCompanion(
        lastSensorTotal: Value(sensorTotal),
        lastReadAt: Value(nowMs),
        updatedAt: Value(nowMs),
      ));

      if (delta <= 0) return;

      await _db.into(_db.stepLogs).insert(StepLogsCompanion.insert(
            profileId: _pid,
            loggedAt: nowMs,
            logDate: logDate,
            steps: delta,
            sensorTotal: sensorTotal,
            source: source,
          ));

      final existing = await (_db.select(_db.dailySummaries)
            ..where(
                (t) => t.profileId.equals(_pid) & t.summaryDate.equals(logDate)))
          .getSingleOrNull();

      if (existing == null) {
        // Hari baru: simpan target yang berlaku saat ini (BR-06).
        final profile = await (_db.select(_db.userProfile)
              ..where((t) => t.id.equals(_pid)))
            .getSingle();
        await _db.into(_db.dailySummaries).insert(
              DailySummariesCompanion.insert(
                profileId: _pid,
                summaryDate: logDate,
                totalSteps: delta,
                targetSteps: profile.dailyStepTarget,
                updatedAt: nowMs,
              ),
            );
      } else {
        await (_db.update(_db.dailySummaries)
              ..where((t) =>
                  t.profileId.equals(_pid) & t.summaryDate.equals(logDate)))
            .write(DailySummariesCompanion(
          totalSteps: Value(existing.totalSteps + delta),
          updatedAt: Value(nowMs),
        ));
      }
    });
  }
}