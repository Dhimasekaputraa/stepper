/// Hasil perhitungan delta antara dua pembacaan sensor.
class DeltaResult {
  const DeltaResult({
    required this.delta,
    required this.isBaseline,
    required this.rebootDetected,
  });

  /// Langkah baru yang harus disimpan.
  final int delta;

  /// True bila ini pembacaan pertama (titik nol, BR-08).
  final bool isBaseline;

  /// True bila sensor_total lebih kecil dari pembacaan terakhir (FR-TRK-02).
  final bool rebootDetected;
}

/// Murni Dart, tanpa UI dan tanpa database, sehingga mudah diuji.
///
/// - [lastSensorTotal] null -> baseline, 0 langkah (BR-08).
/// - sensorTotal >= last    -> delta = selisih.
/// - sensorTotal <  last    -> ponsel reboot, delta = sensorTotal baru (FR-TRK-02).
DeltaResult computeDelta({
  required int? lastSensorTotal,
  required int sensorTotal,
}) {
  if (lastSensorTotal == null) {
    return const DeltaResult(delta: 0, isBaseline: true, rebootDetected: false);
  }
  if (sensorTotal >= lastSensorTotal) {
    return DeltaResult(
      delta: sensorTotal - lastSensorTotal,
      isBaseline: false,
      rebootDetected: false,
    );
  }
  return DeltaResult(
    delta: sensorTotal,
    isBaseline: false,
    rebootDetected: true,
  );
}
