import 'package:pedometer/pedometer.dart';

import '../domain/step_sensor_source.dart';

class PedometerSensorSource implements StepSensorSource {
  const PedometerSensorSource();

  @override
  Stream<SensorReading> get readings =>
      Pedometer.stepCountStream.map((e) => SensorReading(e.steps));

  @override
  Future<SensorReading?> readOnce({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    try {
      return await readings.first.timeout(timeout);
    } catch (_) {
      // Tidak ada sensor, izin ditolak, atau timeout.
      return null;
    }
  }
}