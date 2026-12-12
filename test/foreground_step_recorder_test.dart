import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/core/clock.dart';
import 'package:stepper/services/tracker/foreground_step_recorder.dart';
import 'package:stepper/services/tracker/step_sensor_source.dart';
import 'package:stepper/services/tracker/step_tracker.dart';
import 'package:stepper/services/tracker/tracker_repository.dart';

class _Clock implements Clock {
  @override
  DateTime now() => DateTime(2026, 12, 7, 9, 0);
}

class _Sensor implements StepSensorSource {
  final controller = StreamController<SensorReading>.broadcast();

  @override
  Stream<SensorReading> get readings => controller.stream;

  @override
  Future<SensorReading?> readOnce({
    Duration timeout = const Duration(seconds: 5),
  }) async =>
      null;
}

class _Repo implements TrackerRepository {
  int? lastTotal;
  int saves = 0;

  @override
  Future<TrackerSnapshot?> getState() async =>
      TrackerSnapshot(lastSensorTotal: lastTotal);

  @override
  Future<void> saveReading({
    required int sensorTotal,
    required int delta,
    required DateTime at,
    required String logDate,
    required String source,
  }) async {
    saves++;
    lastTotal = sensorTotal;
  }
}

Future<void> _settleAsync([
  Duration delay = const Duration(milliseconds: 50),
]) async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(delay);
}

void main() {
  late _Sensor sensor;
  late _Repo repo;
  late ForegroundStepRecorder recorder;
  late int notified;

  setUp(() {
    sensor = _Sensor();
    repo = _Repo();
    notified = 0;
    recorder = ForegroundStepRecorder(
      sensor: sensor,
      tracker: StepTracker(sensor: sensor, repository: repo, clock: _Clock()),
      onRecorded: () => notified++,
      throttle: const Duration(seconds: 1),
    );
  });

  tearDown(() async {
    await testerRunSafeStop(recorder);
    await sensor.controller.close();
  });

  testWidgets('pembacaan pertama ditulis segera tanpa menunggu jeda',
      (tester) async {
    await tester.runAsync(() async {
      recorder.start();
      await _settleAsync(Duration.zero);

      sensor.controller.add(const SensorReading(1000)); // baseline
      await _settleAsync();
    });

    expect(repo.saves, 1);
    expect(repo.lastTotal, 1000);
  });

  testWidgets('setelah jeda selesai, langkah berikutnya langsung ditulis',
      (tester) async {
    await tester.runAsync(() async {
      recorder.start();
      await _settleAsync(Duration.zero);

      sensor.controller.add(const SensorReading(1000)); // baseline (delta = 0)
      await _settleAsync();

      // Tunggu jeda throttle (1 detik) selesai sepenuhnya.
      await Future<void>.delayed(const Duration(seconds: 1, milliseconds: 100));

      sensor.controller.add(const SensorReading(1001)); // delta = 1
      await _settleAsync();
    });

    expect(repo.saves, 2);
    expect(repo.lastTotal, 1001);
    expect(notified, 1);
  });

  testWidgets('beberapa pembacaan dalam satu jeda digabung menjadi satu tulis',
      (tester) async {
    await tester.runAsync(() async {
      recorder.start();
      await _settleAsync(Duration.zero);

      sensor.controller.add(const SensorReading(1000)); // baseline (delta = 0)
      await _settleAsync();

      // Kirim beberapa pembacaan di dalam masa throttle 1 detik.
      sensor.controller.add(const SensorReading(1001));
      sensor.controller.add(const SensorReading(1002));
      sensor.controller.add(const SensorReading(1003));
      await _settleAsync();

      expect(repo.saves, 1); // masih ditahan di _pending

      // Tunggu hingga cooldown berakhir dan _pending ditulis sekali.
      await Future<void>.delayed(const Duration(seconds: 1, milliseconds: 100));
      await _settleAsync();
    });

    expect(repo.saves, 2);
    expect(repo.lastTotal, 1003);
    expect(notified, 1);
  });

  testWidgets('flush menyimpan yang tertunda tanpa menghentikan langganan',
      (tester) async {
    await tester.runAsync(() async {
      recorder.start();
      await _settleAsync(Duration.zero);

      sensor.controller.add(const SensorReading(1000)); // baseline (delta = 0)
      await _settleAsync();

      sensor.controller.add(const SensorReading(1004)); // tertahan
      await _settleAsync();
      expect(repo.saves, 1);

      recorder.flush();
      await _settleAsync();
      expect(repo.saves, 2);
      expect(repo.lastTotal, 1004);
      expect(notified, 1);

      // Tunggu masa throttle sebelumnya agar pembacaan berikutnya tidak tertahan.
      await Future<void>.delayed(const Duration(seconds: 1, milliseconds: 100));

      // Langganan masih hidup: pembacaan berikutnya tetap tercatat.
      sensor.controller.add(const SensorReading(1010));
      await _settleAsync();
      expect(repo.lastTotal, 1010);
      expect(notified, 2);
    });
  });
}

Future<void> testerRunSafeStop(ForegroundStepRecorder recorder) async {
  recorder.stop();
  await _settleAsync(Duration.zero);
}