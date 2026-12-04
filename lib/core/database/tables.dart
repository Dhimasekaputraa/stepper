import 'package:drift/drift.dart';

/// Tepat satu baris (id = 1), BR-02.
class UserProfile extends Table {
  IntColumn get id => integer().check(id.equals(1))();
  TextColumn get nickname => text().withLength(min: 1, max: 30)();
  IntColumn get age => integer()();
  TextColumn get gender => text()(); // 'laki_laki' | 'perempuan'
  RealColumn get heightCm => real()();
  RealColumn get weightKg => real()();
  IntColumn get dailyStepTarget =>
      integer().withDefault(const Constant(10000))();
  IntColumn get dailyCalorieTarget =>
      integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()(); // epoch ms (UTC)
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class UserSettings extends Table {
  IntColumn get profileId =>
      integer().references(UserProfile, #id, onDelete: KeyAction.cascade)();
  BoolColumn get aiConsentGiven =>
      boolean().withDefault(const Constant(false))();
  IntColumn get aiConsentAt => integer().nullable()();
  BoolColumn get weeklySummaryEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get weeklySummaryTime =>
      text().withDefault(const Constant('08:00'))();
  BoolColumn get bellHintSeen => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {profileId};
}

class ReminderSettings extends Table {
  IntColumn get profileId =>
      integer().references(UserProfile, #id, onDelete: KeyAction.cascade)();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get idleIntervalMinutes =>
      integer().withDefault(const Constant(60))();
  BoolColumn get activeWindowEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get activeStart => text()(); // HH:MM
  TextColumn get activeEnd => text()(); // HH:MM
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {profileId};
}

class TrackerState extends Table {
  IntColumn get profileId =>
      integer().references(UserProfile, #id, onDelete: KeyAction.cascade)();

  /// Null = belum ada baseline; pembacaan berikutnya menjadi baseline.
  IntColumn get lastSensorTotal => integer().nullable()();
  IntColumn get lastReadAt => integer().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {profileId};
}

class StepLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(UserProfile, #id, onDelete: KeyAction.cascade)();
  IntColumn get loggedAt => integer()(); // epoch ms
  TextColumn get logDate => text()(); // YYYY-MM-DD (lokal)
  IntColumn get steps => integer()(); // delta
  IntColumn get sensorTotal => integer()();
  TextColumn get source => text()(); // 'monitor' | 'snapshot'
}

class DailySummaries extends Table {
  IntColumn get profileId =>
      integer().references(UserProfile, #id, onDelete: KeyAction.cascade)();
  TextColumn get summaryDate => text()(); // YYYY-MM-DD (lokal)
  IntColumn get totalSteps => integer()();
  IntColumn get targetSteps => integer()(); // target saat hari itu (BR-06)
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {profileId, summaryDate};
}