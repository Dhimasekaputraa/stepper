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

  testWidgets('pembacaan pertama ditulis segera tanpa menunggu jeda',
      (tester) async {
    recorder.start();
    await tester.pump();

    sensor.controller.add(const SensorReading(1000)); // baseline
    await tester.pump();

    expect(repo.saves, 1);
    recorder.stop();
  });

  testWidgets('setelah jeda selesai, langkah berikutnya langsung ditulis',
      (tester) async {
    recorder.start();
    await tester.pump();
    sensor.controller.add(const SensorReading(1000)); // baseline
    await tester.pump();

    await tester.pump(const Duration(seconds: 2)); // jeda selesai

    sensor.controller.add(const SensorReading(1001));
    await tester.pump();

    expect(repo.saves, 2);
    expect(repo.lastTotal, 1001);
    expect(notified, 1);
    recorder.stop();
  });

  testWidgets('beberapa pembacaan dalam satu jeda digabung menjadi satu tulis',
      (tester) async {
    recorder.start();
    await tester.pump();
    sensor.controller.add(const SensorReading(1000)); // baseline
    await tester.pump();

    sensor.controller.add(const SensorReading(1001));
    sensor.controller.add(const SensorReading(1002));
    sensor.controller.add(const SensorReading(1003));
    await tester.pump();
    expect(repo.saves, 1); // masih ditahan

    await tester.pump(const Duration(seconds: 1));
    expect(repo.saves, 2);
    expect(repo.lastTotal, 1003);
    expect(notified, 1);
    recorder.stop();
  });

  testWidgets('flush menyimpan yang tertunda tanpa menghentikan langganan',
      (tester) async {
    recorder.start();
    await tester.pump();
    sensor.controller.add(const SensorReading(1000)); // baseline
    await tester.pump();
    sensor.controller.add(const SensorReading(1004)); // tertahan
    await tester.pump();
    expect(repo.saves, 1);

    recorder.flush();
    await tester.pump();
    expect(repo.saves, 2);
    expect(repo.lastTotal, 1004);

    // Langganan masih hidup: pembacaan berikutnya tetap tercatat.
    sensor.controller.add(const SensorReading(1010));
    await tester.pump();
    expect(repo.lastTotal, 1010);
    recorder.stop();
  });
}
