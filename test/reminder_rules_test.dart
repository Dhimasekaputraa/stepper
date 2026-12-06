import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/services/reminder/reminder_rules.dart';

ReminderInput input({
  required DateTime now,
  String start = '08:00',
  String end = '20:00',
  int interval = 60,
  DateTime? lastStepAt,
  DateTime? lastReminderAt,
  int sentToday = 0,
  bool enabled = true,
  DateTime? notBefore,
  Duration slack = Duration.zero,
}) {
  return ReminderInput(
    enabled: enabled,
    startMinute: hmToMinutes(start),
    endMinute: hmToMinutes(end),
    intervalMinutes: interval,
    now: now,
    lastStepAt: lastStepAt,
    lastReminderAt: lastReminderAt,
    sentToday: sentToday,
    notBefore: notBefore,
    slack: slack,
  );
}

DateTime at(int h, int m) => DateTime(2026, 12, 7, h, m);

ReminderDecision decide(ReminderInput i) => evaluateReminder(i).decision;

void main() {
  group('evaluateReminder', () {
    test('dimatikan -> tidak ada pengingat', () {
      expect(decide(input(now: at(12, 0), enabled: false)),
          ReminderDecision.notEnabled);
    });

    test('di luar rentang: sebelum mulai dan pada/setelah selesai (BR-19)', () {
      expect(decide(input(now: at(7, 59))), ReminderDecision.outsideWindow);
      expect(decide(input(now: at(20, 0))), ReminderDecision.outsideWindow);
      expect(decide(input(now: at(21, 30))), ReminderDecision.outsideWindow);
    });

    test('tanpa langkah: basis = jam mulai, jatuh tempo mulai + interval', () {
      expect(decide(input(now: at(8, 59))), ReminderDecision.notDue);
      final e = evaluateReminder(input(now: at(9, 0)));
      expect(e.decision, ReminderDecision.notify);
      expect(e.idleMinutes, 60);
    });

    test('langkah terakhir menjadi basis (BR-18)', () {
      final step = at(9, 30);
      expect(decide(input(now: at(10, 29), lastStepAt: step)),
          ReminderDecision.notDue);
      expect(decide(input(now: at(10, 30), lastStepAt: step)),
          ReminderDecision.notify);
    });

    test('langkah sebelum jam mulai diabaikan', () {
      expect(decide(input(now: at(8, 59), lastStepAt: at(6, 0))),
          ReminderDecision.notDue);
      expect(decide(input(now: at(9, 0), lastStepAt: at(6, 0))),
          ReminderDecision.notify);
    });

    test('berulang tiap interval selama masih pasif', () {
      final reminder = at(9, 0);
      expect(decide(input(now: at(9, 59), lastReminderAt: reminder)),
          ReminderDecision.notDue);
      expect(decide(input(now: at(10, 0), lastReminderAt: reminder)),
          ReminderDecision.notify);
    });

    test('langkah setelah pengingat mengatur ulang hitungan (BR-20)', () {
      final i = input(
        now: at(10, 0),
        lastReminderAt: at(9, 0),
        lastStepAt: at(9, 20),
      );
      expect(decide(i), ReminderDecision.notDue); // basis 09.20 -> due 10.20
    });

    test('batas harian 8 pengingat (BR-22)', () {
      expect(decide(input(now: at(15, 0), sentToday: 8)),
          ReminderDecision.dailyLimit);
      expect(decide(input(now: at(15, 0), sentToday: 7)),
          ReminderDecision.notify);
    });

    test('interval 15 menit', () {
      expect(decide(input(now: at(8, 15), interval: 15)),
          ReminderDecision.notify);
      expect(decide(input(now: at(8, 14), interval: 15)),
          ReminderDecision.notDue);
    });
  });

  group('validateReminderConfig', () {
    test('valid', () {
      expect(
          validateReminderConfig(
              start: '08:00', end: '17:00', intervalMinutes: 60),
          isNull);
    });
    test('selesai sebelum/sama dengan mulai ditolak', () {
      expect(
          validateReminderConfig(
              start: '09:00', end: '09:00', intervalMinutes: 15),
          isNotNull);
      expect(
          validateReminderConfig(
              start: '10:00', end: '09:00', intervalMinutes: 15),
          isNotNull);
    });
    test('durasi di bawah 30 menit ditolak', () {
      expect(
          validateReminderConfig(
              start: '09:00', end: '09:20', intervalMinutes: 15),
          isNotNull);
      expect(
          validateReminderConfig(
              start: '09:00', end: '09:30', intervalMinutes: 15),
          isNull);
    });
    test('interval lebih panjang dari rentang ditolak (BR-15)', () {
      expect(
          validateReminderConfig(
              start: '09:00', end: '10:00', intervalMinutes: 90),
          isNotNull);
      expect(
          validateReminderConfig(
              start: '09:00', end: '10:00', intervalMinutes: 60),
          isNull);
    });
  });

  group('reminderSleepWarning (BR-14)', () {
    test('rentang siang tanpa peringatan', () {
      expect(reminderSleepWarning(start: '05:00', end: '20:00'), isNull);
      expect(reminderSleepWarning(start: '08:00', end: '23:00'), isNull);
    });
    test('mencakup jam tidur -> peringatan', () {
      expect(reminderSleepWarning(start: '04:30', end: '10:00'), isNotNull);
      expect(reminderSleepWarning(start: '18:00', end: '23:30'), isNotNull);
    });
  });

  group('notBefore dan toleransi', () {
    test('baru dinyalakan di tengah rentang: tidak langsung mengingatkan', () {
      // Rentang mulai 05.00, dinyalakan 06.00, interval 15 menit.
      final base = input(
        now: at(6, 3),
        start: '05:00',
        interval: 15,
        notBefore: at(6, 0),
      );
      expect(decide(base), ReminderDecision.notDue);
      expect(
        decide(input(
          now: at(6, 15),
          start: '05:00',
          interval: 15,
          notBefore: at(6, 0),
        )),
        ReminderDecision.notify,
      );
    });

    test('notBefore sebelum jam mulai tidak berpengaruh', () {
      expect(
        decide(input(now: at(8, 14), interval: 15, notBefore: at(6, 0))),
        ReminderDecision.notDue,
      );
    });

    test('toleransi: boleh sedikit lebih awal dari jatuh tempo', () {
      const slack = Duration(minutes: 3);
      expect(decide(input(now: at(8, 11), interval: 15, slack: slack)),
          ReminderDecision.notDue);
      expect(decide(input(now: at(8, 12), interval: 15, slack: slack)),
          ReminderDecision.notify);
    });

    test('pengingat 15 menit tidak melompat jadi 30 bila pengecekan sedikit lebih awal',
        () {
      const slack = Duration(minutes: 3);
      final reminder = at(9, 0);
      // Pengecekan berikutnya datang 14 menit kemudian.
      expect(
        decide(input(
          now: at(9, 14),
          interval: 15,
          lastReminderAt: reminder,
          slack: slack,
        )),
        ReminderDecision.notify,
      );
    });
  });

}
