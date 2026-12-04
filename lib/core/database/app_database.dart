import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    UserProfile,
    UserSettings,
    ReminderSettings,
    TrackerState,
    StepLogs,
    DailySummaries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'stepper'));

  /// Id tunggal profil (BR-02).
  static const profileId = 1;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          // Wajib agar ON DELETE CASCADE bekerja (hapus semua data, BR-34).
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}