// Aturan Pengingat Gerak (BR-14..BR-23). Murni Dart, tanpa UI dan database.

/// Pilihan interval (BR-15). Kolom database membatasi 15-120.
const List<int> kReminderIntervals = [15, 30, 45, 60, 90, 120];

/// Maksimal pengingat per hari (BR-22). Sama dengan CHECK sequence_no 1..8.
const int kReminderDailyLimit = 8;

const int kMinReminderWindowMinutes = 30;

/// Toleransi jatuh tempo. WorkManager berjalan tiap 15 menit dengan sedikit
/// selisih waktu; tanpa toleransi, pengecekan yang datang beberapa detik
/// sebelum jatuh tempo melewatkan satu putaran penuh (15 menit jadi 30).
const Duration kReminderSlack = Duration(minutes: 3);

/// "08:30" -> 510.
int hmToMinutes(String hhmm) {
  final parts = hhmm.split(':');
  final h = int.tryParse(parts.first) ?? 0;
  final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  return h * 60 + m;
}

/// Pesan galat bila konfigurasi tidak valid, null bila valid.
String? validateReminderConfig({
  required String start,
  required String end,
  required int intervalMinutes,
}) {
  final s = hmToMinutes(start);
  final e = hmToMinutes(end);
  if (e <= s) return 'Jam selesai harus setelah jam mulai.';
  final duration = e - s;
  if (duration < kMinReminderWindowMinutes) {
    return 'Rentang waktu minimal $kMinReminderWindowMinutes menit.';
  }
  if (intervalMinutes > duration) {
    return 'Interval tidak boleh lebih panjang dari rentang waktu.';
  }
  return null;
}

/// Peringatan (tidak memblokir) bila rentang mencakup jam tidur 23.00-05.00.
String? reminderSleepWarning({required String start, required String end}) {
  final s = hmToMinutes(start);
  final e = hmToMinutes(end);
  if (s < 5 * 60 || e > 23 * 60) {
    return 'Rentang ini mencakup jam tidur, notifikasi bisa muncul tengah malam.';
  }
  return null;
}

enum ReminderDecision {
  notEnabled,
  sensorUnavailable,
  outsideWindow,
  dailyLimit,
  notDue,
  suppressedNoPermission,
  notify,
}

class ReminderInput {
  const ReminderInput({
    required this.enabled,
    required this.startMinute,
    required this.endMinute,
    required this.intervalMinutes,
    required this.now,
    required this.lastStepAt,
    required this.lastReminderAt,
    required this.sentToday,
    this.dailyLimit = kReminderDailyLimit,
    this.notBefore,
    this.slack = kReminderSlack,
  });

  final bool enabled;
  final int startMinute;
  final int endMinute;
  final int intervalMinutes;
  final DateTime now;

  /// Waktu pembacaan terakhir yang mencatat langkah hari ini.
  final DateTime? lastStepAt;

  /// Waktu pengingat terakhir hari ini (terkirim atau ditekan).
  final DateTime? lastReminderAt;
  final int sentToday;
  final int dailyLimit;

  /// Batas bawah basis: kapan pengingat dinyalakan atau terakhir diubah.
  /// Mencegah pengingat langsung muncul karena "pasif sejak jam mulai" ketika
  /// pengingat baru dinyalakan di tengah rentang.
  final DateTime? notBefore;

  final Duration slack;
}

class ReminderEvaluation {
  const ReminderEvaluation(this.decision, {this.idleMinutes = 0});

  final ReminderDecision decision;

  /// Lama pasif sejak basis; hanya bermakna bila decision == notify.
  final int idleMinutes;
}

/// Menentukan apakah pengingat harus dikirim sekarang.
///
/// Jatuh tempo = basis + interval - toleransi, dengan basis = yang paling akhir
/// dari jam mulai, waktu dinyalakan, langkah terakhir, dan pengingat terakhir
/// (BR-18). Pengingat
/// hanya dikirim pada jam mulai <= sekarang < jam selesai (BR-19).
ReminderEvaluation evaluateReminder(ReminderInput i) {
  if (!i.enabled) {
    return const ReminderEvaluation(ReminderDecision.notEnabled);
  }

  final nowMinute = i.now.hour * 60 + i.now.minute;
  if (nowMinute < i.startMinute || nowMinute >= i.endMinute) {
    return const ReminderEvaluation(ReminderDecision.outsideWindow);
  }

  if (i.sentToday >= i.dailyLimit) {
    return const ReminderEvaluation(ReminderDecision.dailyLimit);
  }

  var base = DateTime(
    i.now.year,
    i.now.month,
    i.now.day,
    i.startMinute ~/ 60,
    i.startMinute % 60,
  );
  final notBefore = i.notBefore;
  if (notBefore != null && notBefore.isAfter(base)) base = notBefore;
  final lastStep = i.lastStepAt;
  if (lastStep != null && lastStep.isAfter(base)) base = lastStep;
  final lastReminder = i.lastReminderAt;
  if (lastReminder != null && lastReminder.isAfter(base)) base = lastReminder;

  final due = base.add(Duration(minutes: i.intervalMinutes)).subtract(i.slack);
  if (i.now.isBefore(due)) {
    return const ReminderEvaluation(ReminderDecision.notDue);
  }
  return ReminderEvaluation(
    ReminderDecision.notify,
    idleMinutes: i.now.difference(base).inMinutes,
  );
}
