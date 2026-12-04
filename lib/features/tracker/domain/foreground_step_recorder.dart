import 'dart:async';

import 'step_sensor_source.dart';
import 'step_tracker.dart';

/// Mencatat langkah selama aplikasi terbuka (foreground).
///
/// - start(): snapshot langsung, lalu mendengarkan stream sensor.
/// - Pembacaan di-throttle agar database tidak ditulis di setiap langkah.
/// - stop(): menyimpan pembacaan tertunda lalu berhenti (mis. saat ke latar
///   belakang). Langkah selama latar belakang tertangkap lewat delta sensor
///   pada start() berikutnya.
class ForegroundStepRecorder {
  ForegroundStepRecorder({
    required this.sensor,
    required this.tracker,
    this.throttle = const Duration(seconds: 5),
  });

  final StepSensorSource sensor;
  final StepTracker tracker;
  final Duration throttle;

  StreamSubscription<SensorReading>? _sub;
  Timer? _timer;
  SensorReading? _pending;

  void start() {
    stop();
    unawaited(_safe(() => tracker.recordSnapshot()));
    _sub = sensor.readings.listen(
      _onReading,
      onError: (_) {}, // izin ditolak / sensor tidak ada: diam saja
      cancelOnError: false,
    );
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    if (_pending != null) _flush();
    _timer?.cancel();
    _timer = null;
  }

  void _onReading(SensorReading reading) {
    _pending = reading;
    _timer ??= Timer(throttle, _flush);
  }

  void _flush() {
    _timer = null;
    final reading = _pending;
    _pending = null;
    if (reading != null) {
      unawaited(_safe(() => tracker.recordReading(reading)));
    }
  }

  Future<void> _safe(Future<void> Function() task) async {
    try {
      await task();
    } catch (_) {
      // Kegagalan satu pencatatan tidak boleh menjatuhkan aplikasi.
    }
  }
}
