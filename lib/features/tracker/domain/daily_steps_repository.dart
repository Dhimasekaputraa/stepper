class DailyStepsRecord {
  const DailyStepsRecord(this.date, this.steps);

  /// YYYY-MM-DD (lokal).
  final String date;
  final int steps;
}

abstract class DailyStepsRepository {
  /// Total langkah pada [logDate]. 0 bila belum ada catatan.
  Stream<int> watchSteps(String logDate);

  /// Catatan harian dari [startDate] sampai [endDate] (inklusif, YYYY-MM-DD).
  /// Hari tanpa catatan tidak muncul di daftar.
  Stream<List<DailyStepsRecord>> watchRange(String startDate, String endDate);
}
