import '../constants.dart';

enum ActivityWindow {
  morning('Pagi Hari', '06.00 - 09.00', '06:00', '09:00'),
  evening('Sore Hari', '16.00 - 18.30', '16:00', '18:30'),
  flexible('Fleksibel', 'Seharian Penuh', '05:00', '20:00');

  const ActivityWindow(this.title, this.subtitle, this.start, this.end);

  final String title;
  final String subtitle;
  final String start;
  final String end;

  bool get restrictsTime => this != ActivityWindow.flexible;
}

class ReminderSettings {
  const ReminderSettings({
    this.reminderEnabled = false,
    this.idleIntervalMinutes = 60,
    this.activeWindowEnabled = false,
    this.activeStart = '05:00',
    this.activeEnd = '20:00',
    this.updatedAt,
  });

  final bool reminderEnabled;
  final int idleIntervalMinutes;
  final bool activeWindowEnabled;
  final String activeStart;
  final String activeEnd;

  // Terakhir diubah (dibaca dari database). Dipakai sebagai batas bawah
  // hitungan pasif. Null bila belum pernah dibaca dari database.
  final DateTime? updatedAt;

  factory ReminderSettings.fromWindow(ActivityWindow window) {
    return ReminderSettings(
      activeWindowEnabled: window.restrictsTime,
      activeStart: window.start,
      activeEnd: window.end,
    );
  }

  /// Satu sakelar Pengingat Gerak: kolom active_window_enabled selalu
  /// mengikuti reminder_enabled, sehingga skema database tidak perlu diubah.
  factory ReminderSettings.configured({
    required bool enabled,
    required String start,
    required String end,
    required int intervalMinutes,
  }) {
    return ReminderSettings(
      reminderEnabled: enabled,
      idleIntervalMinutes: intervalMinutes,
      activeWindowEnabled: enabled,
      activeStart: start,
      activeEnd: end,
    );
  }

  ReminderSettings copyWith({
    bool? reminderEnabled,
    int? idleIntervalMinutes,
    bool? activeWindowEnabled,
    String? activeStart,
    String? activeEnd,
  }) {
    return ReminderSettings(
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      idleIntervalMinutes: idleIntervalMinutes ?? this.idleIntervalMinutes,
      activeWindowEnabled: activeWindowEnabled ?? this.activeWindowEnabled,
      activeStart: activeStart ?? this.activeStart,
      activeEnd: activeEnd ?? this.activeEnd,
      updatedAt: updatedAt,
    );
  }

  factory ReminderSettings.fromMap(Map<String, Object?> m) {
    return ReminderSettings(
      reminderEnabled: (m['reminder_enabled'] as num) != 0,
      idleIntervalMinutes: (m['idle_interval_minutes'] as num).toInt(),
      activeWindowEnabled: (m['active_window_enabled'] as num) != 0,
      activeStart: m['active_start'] as String? ?? '05:00',
      activeEnd: m['active_end'] as String? ?? '20:00',
      updatedAt: m['updated_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch((m['updated_at'] as num).toInt()),
    );
  }

  Map<String, Object?> toMap() => {
        'profile_id': kProfileId,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'idle_interval_minutes': idleIntervalMinutes,
        'active_window_enabled': activeWindowEnabled ? 1 : 0,
        'active_start': activeStart,
        'active_end': activeEnd,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      };
}
