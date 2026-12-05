/// Cuplikan tracker_state yang dibutuhkan logika domain.
class TrackerSnapshot {
  const TrackerSnapshot({required this.lastSensorTotal});

  /// Null berarti belum ada pembacaan sejak onboarding (pembacaan berikutnya
  /// menjadi baseline).
  final int? lastSensorTotal;
}

abstract class TrackerRepository {
  /// Null bila profil belum ada (onboarding belum selesai).
  Future<TrackerSnapshot?> getState();

  /// Menyimpan satu pembacaan dalam SATU transaksi (FR-TRK-03):
  ///  - memperbarui tracker_state (last_sensor_total, last_read_at),
  ///  - bila [delta] > 0: menambah step_logs dan memperbarui daily_summaries.
  Future<void> saveReading({
    required int sensorTotal,
    required int delta,
    required DateTime at,
    required String logDate,
    required String source, // 'monitor' | 'snapshot'
  });
}
