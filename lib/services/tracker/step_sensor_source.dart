/// Satu pembacaan sensor: hitungan kumulatif langkah sejak ponsel menyala
/// (sensor_total di SRS).
class SensorReading {
  const SensorReading(this.total);

  final int total;
}

/// Antarmuka sensor langkah. Implementasi asli memakai plugin pedometer,
/// sedangkan tes memakai fake.
abstract class StepSensorSource {
  /// Aliran pembacaan terus-menerus (dipakai saat pemantauan / layar terbuka).
  Stream<SensorReading> get readings;

  /// Pembacaan sesaat untuk snapshot. Mengembalikan null bila sensor
  /// tidak tersedia, izin ditolak, atau tidak menjawab dalam [timeout].
  Future<SensorReading?> readOnce({
    Duration timeout = const Duration(seconds: 5),
  });
}
