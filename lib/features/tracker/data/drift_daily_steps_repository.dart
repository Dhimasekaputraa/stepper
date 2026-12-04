import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/daily_steps_repository.dart';

class DriftDailyStepsRepository implements DailyStepsRepository {
  DriftDailyStepsRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<int> watchSteps(String logDate) {
    return (_db.select(_db.dailySummaries)
          ..where((t) =>
              t.profileId.equals(AppDatabase.profileId) &
              t.summaryDate.equals(logDate)))
        .watchSingleOrNull()
        .map((r) => r?.totalSteps ?? 0);
  }

  @override
  Stream<List<DailyStepsRecord>> watchRange(
    String startDate,
    String endDate,
  ) {
    return (_db.select(_db.dailySummaries)
          ..where((t) =>
              t.profileId.equals(AppDatabase.profileId) &
              t.summaryDate.isBetweenValues(startDate, endDate)))
        .watch()
        .map((rows) => [
              for (final r in rows) DailyStepsRecord(r.summaryDate, r.totalSteps),
            ]);
  }
}
