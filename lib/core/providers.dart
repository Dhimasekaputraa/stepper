import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/profile/data/drift_profile_repository.dart';
import '../features/profile/domain/profile.dart';
import '../features/profile/domain/profile_repository.dart';
import '../features/tracker/data/drift_daily_steps_repository.dart';
import '../features/tracker/data/drift_tracker_repository.dart';
import '../features/tracker/data/pedometer_sensor_source.dart';
import '../features/tracker/domain/daily_steps_repository.dart';
import '../features/tracker/domain/foreground_step_recorder.dart';
import '../features/tracker/domain/step_sensor_source.dart';
import '../features/tracker/domain/step_tracker.dart';
import '../features/tracker/domain/tracker_repository.dart';
import '../features/tracker/domain/week_summary.dart';
import 'clock.dart';
import 'database/app_database.dart';

/// Titik perakitan dependensi (composition root).

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final clockProvider = Provider<Clock>((_) => const SystemClock());

final stepSensorProvider =
    Provider<StepSensorSource>((_) => const PedometerSensorSource());

final trackerRepositoryProvider = Provider<TrackerRepository>(
  (ref) => DriftTrackerRepository(ref.watch(databaseProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => DriftProfileRepository(ref.watch(databaseProvider)),
);

final dailyStepsRepositoryProvider = Provider<DailyStepsRepository>(
  (ref) => DriftDailyStepsRepository(ref.watch(databaseProvider)),
);

final stepTrackerProvider = Provider<StepTracker>(
  (ref) => StepTracker(
    sensor: ref.watch(stepSensorProvider),
    repository: ref.watch(trackerRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final foregroundRecorderProvider = Provider<ForegroundStepRecorder>((ref) {
  final recorder = ForegroundStepRecorder(
    sensor: ref.watch(stepSensorProvider),
    tracker: ref.watch(stepTrackerProvider),
  );
  ref.onDispose(recorder.stop);
  return recorder;
});

final hasProfileProvider = StreamProvider<bool>(
  (ref) => ref.watch(profileRepositoryProvider).watchHasProfile(),
);

final profileProvider = StreamProvider<Profile?>(
  (ref) => ref.watch(profileRepositoryProvider).watchProfile(),
);

/// Langkah hari ini. Di-invalidate saat aplikasi resume agar pergantian hari
/// (00.00) terbawa.
final todayStepsProvider = StreamProvider<int>((ref) {
  final today = toLogDate(ref.watch(clockProvider).now());
  return ref.watch(dailyStepsRepositoryProvider).watchSteps(today);
});

/// Rekap minggu berjalan (Senin-Minggu) untuk grafik dan ringkasan (BR-09).
/// Di-invalidate saat aplikasi resume, sama seperti [todayStepsProvider].
final weekSummaryProvider = StreamProvider<WeekSummary>((ref) {
  final onboardedAt = ref.watch(profileProvider).value?.createdAt;
  if (onboardedAt == null) return const Stream.empty();

  final now = ref.watch(clockProvider).now();
  return ref
      .watch(dailyStepsRepositoryProvider)
      .watchRange(toLogDate(mondayOf(now)), toLogDate(sundayOf(now)))
      .map(
        (records) => buildWeek(
          today: now,
          onboardingDate: onboardedAt,
          stepsByDate: {for (final r in records) r.date: r.steps},
        ),
      );
});
