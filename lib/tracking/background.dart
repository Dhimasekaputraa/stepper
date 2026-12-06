import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:workmanager/workmanager.dart';

import '../core/formatters.dart';
import '../data/database/app_database.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/step_repository.dart';
import 'step_sensor.dart';
import 'step_tracker.dart';
import 'tracking_logic.dart';


const String kSnapshotTaskName = 'stepper_step_snapshot';
const int kTrackerServiceId = 1001;

@pragma('vm:entry-point')
void trackerCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    DartPluginRegistrant.ensureInitialized();
    try {
      final db = await AppDatabase.open();
      final result = await StepTracker(steps: StepRepository(db.db)).snapshot();
      debugPrint('Snapshot latar belakang: ${result.status.name} '
          '(${result.steps} langkah)');
      return true;
    } catch (e) {
      debugPrint('Snapshot latar belakang gagal: $e');
      return false; 
    }
  });
}

@pragma('vm:entry-point')
void startTrackerService() {
  FlutterForegroundTask.setTaskHandler(StepTaskHandler());
}

class StepTaskHandler extends TaskHandler {
  StreamSubscription<int>? _subscription;
  int? _latestTotal;
  StepRepository? _steps;
  ProfileRepository? _profiles;
  bool _busy = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    DartPluginRegistrant.ensureInitialized();
    final db = await AppDatabase.open();
    _steps = StepRepository(db.db);
    _profiles = ProfileRepository(db.db);

    try {
      final stream = await const PedometerStepSensor().totalStream();
      _subscription = stream.listen(
        (total) => _latestTotal = total,
        onError: (Object error) => debugPrint('Sensor error di service: $error'),
      );
    } catch (e) {
      debugPrint('Gagal mendengarkan sensor di service: $e');
    }
    await _tick();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    unawaited(_tick());
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> _tick() async {
    final steps = _steps;
    final profiles = _profiles;
    if (steps == null || profiles == null || _busy) return;
    _busy = true;
    try {
      final now = DateTime.now();
      final reminder = await profiles.getReminder();
      if (!shouldMonitor(reminder, now)) {
        await FlutterForegroundTask.stopService();
        return;
      }

      var total = _latestTotal;
      total ??= (await const PedometerStepSensor()
              .readOnce(timeout: const Duration(seconds: 4)))
          .total;
      if (total != null) {
        await steps.recordSensorReading(sensorTotal: total, at: now);
      }

      final today = await steps.stepsOn(now);
      await FlutterForegroundTask.updateService(
        notificationText: 'Langkah hari ini: ${formatInt(today)}',
      );
      FlutterForegroundTask.sendDataToMain({'event': 'steps'});
    } catch (e) {
      debugPrint('Tick pemantauan gagal: $e');
    } finally {
      _busy = false;
    }
  }
}
