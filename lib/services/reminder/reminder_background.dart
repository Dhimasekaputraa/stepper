import 'dart:io' show Platform;

import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:workmanager/workmanager.dart';

import '../../core/clock.dart';
import '../../data/database/app_database.dart';
import '../../data/models/reminder_settings.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/reminder_log_repository.dart';
import '../../data/repositories/sqflite_tracker_repository.dart';
import '../tracker/pedometer_sensor_source.dart';
import '../tracker/step_tracker.dart';
import 'reminder_checker.dart';
import 'reminder_notifier.dart';
import 'reminder_rules.dart';
import 'reminder_trace.dart';

const _taskName = 'moveReminderCheck';
const _uniqueName = 'move-reminder-check';

/// Titik masuk WorkManager. Berjalan di isolate terpisah, jadi semua
/// dependensi dibuat ulang di dalamnya.
@pragma('vm:entry-point')
void reminderCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      final decision = await runReminderCheck();
      debugPrint('[ReminderCheck] hasil: $decision');
    } catch (e, st) {
      debugPrint('[ReminderCheck] gagal: $e\n$st');
    }
    return true;
  });
}

Future<ReminderDecision> runReminderCheck() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Jangan menutup database di sini: sqflite memakai satu koneksi native per
  // path, jadi menutupnya dari isolate ini juga menutup koneksi aplikasi.
  final appDb = await AppDatabase.open();
  final db = appDb.db;

  final notifier = ReminderNotifier();
  await notifier.init();

  final checker = ReminderChecker(
      tracker: StepTracker(
        sensor: const PedometerSensorSource(),
        repository: SqfliteTrackerRepository(db),
        clock: const SystemClock(),
      ),
      loadSettings: ProfileRepository(db).getReminder,
      logs: ReminderLogRepository(db),
      showNotification: notifier.showMoveReminder,
      hasNotificationPermission: () async =>
          (await Permission.notification.status).isGranted,
      clock: const SystemClock(),
      allowStaleOnSensorUnavailable: true,
      trace: ReminderTrace.write,
    );
  await ReminderTrace.write('--- worker mulai');
  final decision = await checker.run();
  await ReminderTrace.write('--- worker selesai: ${decision.name}');
  return decision;
}

/// Menjadwalkan pengecekan berkala (minimum Android: 15 menit).
class ReminderScheduler {
  const ReminderScheduler._();

  static Future<void> init() async {
    if (!Platform.isAndroid) return;
    await Workmanager().initialize(reminderCallbackDispatcher);
  }

  /// Menyalakan atau mematikan pengecekan sesuai pengaturan.
  static Future<void> apply(ReminderSettings settings) async {
    if (!Platform.isAndroid) return;
    try {
      if (settings.reminderEnabled) {
        await Workmanager().registerPeriodicTask(
          _uniqueName,
          _taskName,
          frequency: const Duration(minutes: 15),
        );
      } else {
        await Workmanager().cancelByUniqueName(_uniqueName);
      }
    } catch (e) {
      debugPrint('[ReminderScheduler] gagal menjadwalkan: $e');
    }
  }
}
