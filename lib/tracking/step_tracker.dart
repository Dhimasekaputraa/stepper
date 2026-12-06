import '../data/repositories/step_repository.dart';
import 'step_sensor.dart';

enum SnapshotStatus {
  recorded,
  unchanged,
  baseline,
  noReading,
  sensorUnavailable,
}

class SnapshotResult {
  const SnapshotResult(this.status, [this.steps = 0]);

  final SnapshotStatus status;
  final int steps;
}


class StepTracker {
  StepTracker({
    required StepRepository steps,
    PedometerStepSensor sensor = const PedometerStepSensor(),
  })  : _steps = steps,
        _sensor = sensor;

  final StepRepository _steps;
  final PedometerStepSensor _sensor;

  Future<SnapshotResult> snapshot({
    Duration timeout = const Duration(seconds: 6),
  }) async {
    final reading = await _sensor.readOnce(timeout: timeout);
    switch (reading.status) {
      case SensorStatus.unavailable:
        return const SnapshotResult(SnapshotStatus.sensorUnavailable);
      case SensorStatus.timeout:
        return const SnapshotResult(SnapshotStatus.noReading);
      case SensorStatus.value:
        return recordTotal(reading.total!, DateTime.now());
    }
  }

  Future<SnapshotResult> recordTotal(int total, DateTime at) async {
    final delta = await _steps.recordSensorReading(sensorTotal: total, at: at);
    if (delta.isBaseline) return const SnapshotResult(SnapshotStatus.baseline);
    if (delta.steps > 0) {
      return SnapshotResult(SnapshotStatus.recorded, delta.steps);
    }
    return const SnapshotResult(SnapshotStatus.unchanged);
  }
}
