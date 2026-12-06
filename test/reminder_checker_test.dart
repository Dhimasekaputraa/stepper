import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/core/clock.dart';
import 'package:stepper/data/models/reminder_settings.dart';
import 'package:stepper/services/reminder/reminder_checker.dart';
import 'package:stepper/services/reminder/reminder_log_store.dart';
import 'package:stepper/services/reminder/reminder_rules.dart';
import 'package:stepper/services/tracker/step_sensor_source.dart';
import 'package:stepper/services/tracker/step_tracker.dart';
import 'package:stepper/services/tracker/tracker_repository.dart';

// ---------------------------------------------------------------- fakes

class FixedClock implements Clock {
  FixedClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;
}

class FakeSensor implements StepSensorSource {
  FakeSensor(this.next);
  SensorReading? next;

  @override
  Stream<SensorReading> get readings => const Stream.empty();

  @override
  Future<SensorReading?> readOnce({
    Duration timeout = const Duration(seconds: 5),
  }) async =>
      next;
}

class FakeTrackerRepo implements TrackerRepository {
  int? lastTotal;
  DateTime? lastStepTime;

  @override
  Future<TrackerSnapshot?> getState() async =>
      TrackerSnapshot(lastSensorTotal: lastTotal);

  @override
  Future<void> saveReading({
    required int sensorTotal,
    required int delta,
    required DateTime at,
    required String logDate,
    required String source,
  }) async {
    lastTotal = sensorTotal;
    if (delta > 0) lastStepTime = at;
  }
}

class FakeLogs implements ReminderLogStore {
  FakeLogs(this.tracker);
  final FakeTrackerRepo tracker;
  final entries = <Map<String, Object?>>[];

  @override
  Future<DateTime?> lastStepAt(String logDate) async => tracker.lastStepTime;

  @override
  Future<ReminderDayState> dayState(String logDate) async => ReminderDayState(
        sentCount: entries.length,
        lastReminderAt:
            entries.isEmpty ? null : entries.last['sentAt'] as DateTime,
      );

  @override
  Future<void> addLog({
    required String logDate,
    required DateTime sentAt,
    required int idleMinutes,
    required String status,
    String? suppressedReason,
  }) async {
    entries.add({
      'sentAt': sentAt,
      'status': status,
      'reason': suppressedReason,
    });
  }
}

DateTime at(int h, int m) => DateTime(2026, 12, 7, h, m);

// ---------------------------------------------------------------- tests

void main() {
  late FixedClock clock;
  late FakeSensor sensor;
  late FakeTrackerRepo trackerRepo;
  late FakeLogs logs;
  late ReminderSettings settings;
  late bool permission;
  late List<int> shown;

  ReminderChecker build({
    int dailyLimit = kReminderDailyLimit,
    Duration slack = Duration.zero,
  }) {
    return ReminderChecker(
      tracker: StepTracker(
        sensor: sensor,
        repository: trackerRepo,
        clock: clock,
      ),
      loadSettings: () async => settings,
      logs: logs,
      showNotification: (minutes) async => shown.add(minutes),
      hasNotificationPermission: () async => permission,
      clock: clock,
      dailyLimit: dailyLimit,
      slack: slack,
    );
  }

  setUp(() {
    clock = FixedClock(at(8, 0));
    sensor = FakeSensor(const SensorReading(1000));
    trackerRepo = FakeTrackerRepo();
    logs = FakeLogs(trackerRepo);
    settings = ReminderSettings.configured(
      enabled: true,
      start: '08:00',
      end: '20:00',
      intervalMinutes: 60,
    );
    permission = true;
    shown = [];
  });

  test('dimatikan: tidak ada pengingat', () async {
    settings = settings.copyWith(reminderEnabled: false);
    expect(await build().run(), ReminderDecision.notEnabled);
    expect(shown, isEmpty);
  });

  test('sensor tidak bisa dibaca: tidak mengirim pengingat palsu', () async {
    sensor.next = null;
    expect(await build().run(), ReminderDecision.sensorUnavailable);
    expect(shown, isEmpty);
  });

  test('pasif: kirim tiap interval, bukan lebih cepat', () async {
    final checker = build();

    expect(await checker.run(), ReminderDecision.notDue); // 08.00 baseline

    clock.current = at(8, 59);
    expect(await checker.run(), ReminderDecision.notDue);

    clock.current = at(9, 0);
    expect(await checker.run(), ReminderDecision.notify);
    expect(shown, [60]);

    clock.current = at(9, 30);
    expect(await checker.run(), ReminderDecision.notDue);

    clock.current = at(10, 0);
    expect(await checker.run(), ReminderDecision.notify);
    expect(shown.length, 2);
  });

  test('langkah baru mengatur ulang hitungan pasif', () async {
    final checker = build();
    await checker.run(); // 08.00 baseline

    clock.current = at(8, 50);
    sensor.next = const SensorReading(1040); // ada 40 langkah
    expect(await checker.run(), ReminderDecision.notDue);

    clock.current = at(9, 0); // 60 menit sejak mulai, tetapi baru 10 menit pasif
    expect(await checker.run(), ReminderDecision.notDue);

    clock.current = at(9, 49);
    expect(await checker.run(), ReminderDecision.notDue);

    clock.current = at(9, 50);
    expect(await checker.run(), ReminderDecision.notify);
  });

  test('di luar rentang: tidak ada pengingat', () async {
    clock.current = at(7, 0);
    expect(await build().run(), ReminderDecision.outsideWindow);

    clock.current = at(20, 0);
    expect(await build().run(), ReminderDecision.outsideWindow);
  });

  test('tanpa izin notifikasi: dicatat sebagai suppressed, tidak ditampilkan',
      () async {
    final checker = build();
    await checker.run(); // 08.00 baseline

    permission = false;
    clock.current = at(9, 0);
    expect(await checker.run(), ReminderDecision.suppressedNoPermission);
    expect(shown, isEmpty);
    expect(logs.entries.single['status'], 'suppressed');
    expect(logs.entries.single['reason'], 'no_permission');
  });

  test('batas harian dihormati', () async {
    final checker = build(dailyLimit: 2);
    await checker.run(); // 08.00 baseline

    for (final hour in [9, 10]) {
      clock.current = at(hour, 0);
      expect(await checker.run(), ReminderDecision.notify);
    }
    clock.current = at(11, 0);
    expect(await checker.run(), ReminderDecision.dailyLimit);
    expect(shown.length, 2);
  });

  test('baru dinyalakan di tengah rentang: tidak langsung mengingatkan',
      () async {
    clock.current = at(10, 0);
    settings = ReminderSettings(
      reminderEnabled: true,
      idleIntervalMinutes: 15,
      activeWindowEnabled: true,
      activeStart: '05:00',
      activeEnd: '20:00',
      updatedAt: at(10, 0),
    );
    final checker = build();

    expect(await checker.run(), ReminderDecision.notDue); // baseline
    expect(shown, isEmpty);

    clock.current = at(10, 15);
    expect(await checker.run(), ReminderDecision.notify);
    expect(shown, [15]);
  });

  test('interval 15 menit tetap tiap 15 menit walau pengecekan agak maju',
      () async {
    settings = ReminderSettings.configured(
      enabled: true,
      start: '08:00',
      end: '20:00',
      intervalMinutes: 15,
    );
    final checker = build(slack: const Duration(minutes: 3));

    await checker.run(); // 08.00 baseline
    clock.current = at(8, 13); // 12 menit sudah cukup dengan toleransi 3
    expect(await checker.run(), ReminderDecision.notify);

    clock.current = at(8, 27); // 14 menit setelah pengingat
    expect(await checker.run(), ReminderDecision.notify);
    expect(shown.length, 2);
  });

  test(
    'sensor tidak terbaca saat fallback aktif: tetap mengevaluasi langkah terakhir',
    () async {
      settings = ReminderSettings.configured(
        enabled: true,
        start: '08:00',
        end: '16:00',
        intervalMinutes: 15,
      );
      trackerRepo.lastStepTime = at(8, 21);
      sensor.next = null;

      final checker = ReminderChecker(
        tracker: StepTracker(
          sensor: sensor,
          repository: trackerRepo,
          clock: clock,
        ),
        loadSettings: () async => settings,
        logs: logs,
        showNotification: (minutes) async => shown.add(minutes),
        hasNotificationPermission: () async => permission,
        clock: clock,
        slack: Duration.zero,
        allowStaleOnSensorUnavailable: true,
      );

      clock.current = at(8, 35);
      expect(await checker.run(), ReminderDecision.notDue);

      clock.current = at(8, 36);
      expect(await checker.run(), ReminderDecision.notify);
      expect(shown, [15]);
    },
  );

}
