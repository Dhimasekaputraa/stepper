import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/core/clock.dart';
import 'package:stepper/features/tracker/domain/step_delta.dart';
import 'package:stepper/features/tracker/domain/step_sensor_source.dart';
import 'package:stepper/features/tracker/domain/step_tracker.dart';
import 'package:stepper/features/tracker/domain/tracker_repository.dart';

// ---------------------------------------------------------------- fakes

class FixedClock implements Clock {
  FixedClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;
}

class FakeSensor implements StepSensorSource {
  FakeSensor([this.next]);
  SensorReading? next;

  @override
  Stream<SensorReading> get readings => const Stream.empty();

  @override
  Future<SensorReading?> readOnce({
    Duration timeout = const Duration(seconds: 5),
  }) async =>
      next;
}

class SavedReading {
  SavedReading(this.sensorTotal, this.delta, this.logDate, this.source);
  final int sensorTotal;
  final int delta;
  final String logDate;
  final String source;
}

class FakeRepo implements TrackerRepository {
  FakeRepo({this.onboarded = true});

  final bool onboarded;
  int? lastSensorTotal;
  final saved = <SavedReading>[];
  int writes = 0;

  @override
  Future<TrackerSnapshot?> getState() async =>
      onboarded ? TrackerSnapshot(lastSensorTotal: lastSensorTotal) : null;

  @override
  Future<void> saveReading({
    required int sensorTotal,
    required int delta,
    required DateTime at,
    required String logDate,
    required String source,
  }) async {
    writes++;
    lastSensorTotal = sensorTotal;
    if (delta > 0) saved.add(SavedReading(sensorTotal, delta, logDate, source));
  }
}

// ---------------------------------------------------------------- tests

void main() {
  group('computeDelta', () {
    test('pembacaan pertama menjadi baseline dengan 0 langkah (BR-08)', () {
      final r = computeDelta(lastSensorTotal: null, sensorTotal: 5000);
      expect(r.isBaseline, isTrue);
      expect(r.delta, 0);
      expect(r.rebootDetected, isFalse);
    });

    test('delta normal = selisih', () {
      final r = computeDelta(lastSensorTotal: 100, sensorTotal: 130);
      expect(r.delta, 30);
      expect(r.isBaseline, isFalse);
      expect(r.rebootDetected, isFalse);
    });

    test('tanpa langkah baru -> delta 0', () {
      final r = computeDelta(lastSensorTotal: 100, sensorTotal: 100);
      expect(r.delta, 0);
      expect(r.rebootDetected, isFalse);
    });

    test('reboot: total lebih kecil -> delta = total baru (FR-TRK-02)', () {
      final r = computeDelta(lastSensorTotal: 9000, sensorTotal: 42);
      expect(r.delta, 42);
      expect(r.rebootDetected, isTrue);
    });
  });

  group('StepTracker', () {
    late FakeRepo repo;
    late FakeSensor sensor;
    late FixedClock clock;
    late StepTracker tracker;

    setUp(() {
      repo = FakeRepo();
      sensor = FakeSensor();
      clock = FixedClock(DateTime(2026, 12, 3, 8, 0));
      tracker = StepTracker(sensor: sensor, repository: repo, clock: clock);
    });

    test('belum onboarding: tidak ada yang dicatat', () async {
      final r = await StepTracker(
        sensor: FakeSensor(const SensorReading(100)),
        repository: FakeRepo(onboarded: false),
        clock: clock,
      ).recordSnapshot();
      expect(r.status, RecordStatus.notOnboarded);
    });

    test('sensor tidak tersedia', () async {
      sensor.next = null;
      final r = await tracker.recordSnapshot();
      expect(r.status, RecordStatus.sensorUnavailable);
      expect(repo.writes, 0);
    });

    test('pembacaan pertama = baseline, belum ada langkah tersimpan', () async {
      sensor.next = const SensorReading(5000);
      final r = await tracker.recordSnapshot();
      expect(r.status, RecordStatus.baselineSet);
      expect(repo.lastSensorTotal, 5000);
      expect(repo.saved, isEmpty);
    });

    test('pembacaan kedua menyimpan delta dengan tanggal lokal', () async {
      sensor.next = const SensorReading(5000);
      await tracker.recordSnapshot();

      clock.current = DateTime(2026, 12, 3, 9, 30);
      sensor.next = const SensorReading(5120);
      final r = await tracker.recordSnapshot(source: 'monitor');

      expect(r.status, RecordStatus.recorded);
      expect(r.delta, 120);
      expect(repo.saved.single.delta, 120);
      expect(repo.saved.single.logDate, '2026-12-03');
      expect(repo.saved.single.source, 'monitor');
    });

    test('reboot di tengah hari tidak menghilangkan langkah', () async {
      sensor.next = const SensorReading(5000);
      await tracker.recordSnapshot();
      sensor.next = const SensorReading(5100);
      await tracker.recordSnapshot();

      sensor.next = const SensorReading(30); // ponsel baru menyala
      final r = await tracker.recordSnapshot();

      expect(r.rebootDetected, isTrue);
      expect(r.delta, 30);
      expect(repo.saved.map((s) => s.delta), [100, 30]);
    });

    test('pembacaan bersamaan diproses berurutan, tanpa hitung ganda', () async {
      sensor.next = const SensorReading(1000);
      await tracker.recordSnapshot();

      final results = await Future.wait([
        tracker.recordReading(const SensorReading(1010)),
        tracker.recordReading(const SensorReading(1010)),
      ]);

      expect(results[0].delta, 10);
      expect(results[1].delta, 0);
      expect(repo.saved.fold<int>(0, (a, s) => a + s.delta), 10);
    });
  });
}