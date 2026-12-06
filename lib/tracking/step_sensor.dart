import 'dart:async';

import 'package:pedometer/pedometer.dart';

enum SensorStatus { value, unavailable, timeout }


class SensorReading {
  const SensorReading.value(int this.total) : status = SensorStatus.value;
  const SensorReading.unavailable()
      : total = null,
        status = SensorStatus.unavailable;
  const SensorReading.timeout()
      : total = null,
        status = SensorStatus.timeout;
  final int? total;
  final SensorStatus status;
}

class PedometerStepSensor {
  const PedometerStepSensor();

  Future<Stream<int>> totalStream() async {
    final Stream<StepCount> stream = await Pedometer.stepCountStream;
    return stream.map((event) => event.steps);
  }

  Future<SensorReading> readOnce({
    Duration timeout = const Duration(seconds: 6),
  }) async {
    try {
      final stream = await totalStream();
      final total = await stream.first.timeout(timeout);
      return SensorReading.value(total);
    } on TimeoutException {
      return const SensorReading.timeout();
    } catch (_) {
      return const SensorReading.unavailable();
    }
  }
}
