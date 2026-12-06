class ReminderDayState {
  const ReminderDayState({required this.sentCount, this.lastReminderAt});

  /// Jumlah baris reminder_logs hari ini (terkirim + ditekan, BR-22).
  final int sentCount;
  final DateTime? lastReminderAt;
}

abstract class ReminderLogStore {
  /// Waktu pembacaan terakhir hari ini yang menambah langkah, null bila belum ada.
  Future<DateTime?> lastStepAt(String logDate);

  Future<ReminderDayState> dayState(String logDate);

  /// [status]: 'sent' | 'suppressed'.
  Future<void> addLog({
    required String logDate,
    required DateTime sentAt,
    required int idleMinutes,
    required String status,
    String? suppressedReason,
  });
}
