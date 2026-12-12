import 'dart:async';

import 'step_sensor_source.dart';
import 'step_tracker.dart';

/// - start(): snapshot langsung, lalu mendengarkan stream sensor.
/// - flush(): menyimpan pembacaan yang tertunda tanpa menghentikan langganan.
///   Dipakai saat aplikasi ke latar belakang
/// - stop(): menyimpan pembacaan tertunda lalu berhenti sepenuhnya.
/// - [onRecorded] dipanggil setelah ada langkah baru tersimpan
class ForegroundStepRecorder {
  ForegroundStepRecorder({
    required this.sensor,
    required this.tracker,
    this.onRecorded,
    this.throttle = const Duration(seconds: 1),
  });

  final StepSensorSource sensor;
  final StepTracker tracker;
  final void Function()? onRecorded;
  final Duration throttle;

  StreamSubscription<SensorReading>? _sub;
  Timer? _cooldown;
  SensorReading? _pending;

  void start() {
    stop();
    unawaited(_run(() => tracker.recordSnapshot()));
    _sub = sensor.readings.listen(
      _onReading,
      onError: (_) {}, // izin ditolak / sensor tidak ada: diam saja
      cancelOnError: false,
    );
  }

  /// Menyimpan pembacaan tertunda, langganan sensor tetap hidup.
  void flush() {
    _cooldown?.cancel();
    _cooldown = null;
    final reading = _pending;
    _pending = null;
    if (reading != null) _emit(reading);
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    flush();
  }

  void _onReading(SensorReading reading) {
    if (_cooldown == null) {
      _emit(reading); // ujung depan: tulis segera
      _cooldown = Timer(throttle, _onCooldownEnd);
    } else {
      _pending = reading; // dalam jeda: simpan yang terbaru saja
    }
  }

  void _onCooldownEnd() {
    _cooldown = null;
    final reading = _pending;
    _pending = null;
    if (reading != null) {
      _emit(reading); // ujung belakang
      _cooldown = Timer(throttle, _onCooldownEnd);
    }
  }

  void _emit(SensorReading reading) {
    unawaited(_run(() => tracker.recordReading(reading)));
  }

  Future<void> _run(Future<RecordResult> Function() task) async {
    try {
      final result = await task();
      if (result.delta > 0) onRecorded?.call();
    } catch (_) {
      // Kegagalan satu pencatatan tidak boleh menjatuhkan aplikasi.
    }
  }
}
