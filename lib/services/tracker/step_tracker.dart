import '../../core/clock.dart';
import '../../core/formatters.dart';
import 'step_delta.dart';
import 'step_sensor_source.dart';
import 'tracker_repository.dart';

enum RecordStatus {
  /// Delta tersimpan (bisa 0 bila tidak ada langkah baru).
  recorded,

  /// Pembacaan pertama menjadi titik nol (BR-08).
  baselineSet,

  /// Profil belum ada; tidak ada yang dicatat.
  notOnboarded,

  /// Sensor tidak tersedia / tidak menjawab.
  sensorUnavailable,
}

class RecordResult {
  const RecordResult({
    required this.status,
    this.delta = 0,
    this.rebootDetected = false,
  });

  final RecordStatus status;
  final int delta;
  final bool rebootDetected;
}

class StepTracker {
  StepTracker({
    required this.sensor,
    required this.repository,
    required this.clock,
  });

  final StepSensorSource sensor;
  final TrackerRepository repository;
  final Clock clock;

  Future<void> _tail = Future.value();

  /// Snapshot: baca sensor sekali lalu catat. Dipanggil saat aplikasi dibuka
  /// atau resume, dan nanti oleh WorkManager (FR-TRK-09).
  Future<RecordResult> recordSnapshot({String source = 'snapshot'}) async {
    final reading = await sensor.readOnce();
    if (reading == null) {
      return const RecordResult(status: RecordStatus.sensorUnavailable);
    }
    return recordReading(reading, source: source);
  }

  /// Mencatat satu pembacaan. Dipanggil berurutan (antrean) agar pembacaan
  /// dari stream dan snapshot yang datang bersamaan tidak saling menimpa.
  Future<RecordResult> recordReading(
    SensorReading reading, {
    String source = 'snapshot',
  }) {
    return _serial(() async {
      final state = await repository.getState();
      if (state == null) {
        return const RecordResult(status: RecordStatus.notOnboarded);
      }

      final result = computeDelta(
        lastSensorTotal: state.lastSensorTotal,
        sensorTotal: reading.total,
      );

      final now = clock.now();
      await repository.saveReading(
        sensorTotal: reading.total,
        delta: result.delta,
        at: now,
        logDate: dateKey(now),
        source: source,
      );

      return RecordResult(
        status:
            result.isBaseline ? RecordStatus.baselineSet : RecordStatus.recorded,
        delta: result.delta,
        rebootDetected: result.rebootDetected,
      );
    });
  }

  Future<T> _serial<T>(Future<T> Function() task) {
    final run = _tail.then((_) => task());
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }
}
