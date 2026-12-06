import '../../core/clock.dart';
import '../../core/formatters.dart';
import '../../data/models/reminder_settings.dart';
import '../tracker/step_tracker.dart';
import 'reminder_log_store.dart';
import 'reminder_rules.dart';

class ReminderChecker {
  ReminderChecker({
    required this.tracker,
    required this.loadSettings,
    required this.logs,
    required this.showNotification,
    required this.hasNotificationPermission,
    required this.clock,
    this.dailyLimit = kReminderDailyLimit,
    this.slack = kReminderSlack,
    this.allowStaleOnSensorUnavailable = false,
    this.trace,
  });

  final StepTracker tracker;
  final Future<ReminderSettings> Function() loadSettings;
  final ReminderLogStore logs;
  final Future<void> Function(int idleMinutes) showNotification;
  final Future<bool> Function() hasNotificationPermission;
  final Clock clock;
  final int dailyLimit;
  final Duration slack;
  final bool allowStaleOnSensorUnavailable;
  final Future<void> Function(String line)? trace;

  Future<ReminderDecision> run() async {
    final settings = await loadSettings();
    if (!settings.reminderEnabled) return ReminderDecision.notEnabled;

    final snapshot = await tracker.recordSnapshot();
    if (snapshot.status == RecordStatus.notOnboarded) {
      return ReminderDecision.notEnabled;
    }

    final sensorOk = snapshot.status != RecordStatus.sensorUnavailable;
    if (!sensorOk && !allowStaleOnSensorUnavailable) {
      await trace?.call('sensorUnavailable');
      return ReminderDecision.sensorUnavailable;
    }

    final now = clock.now();
    final day = dateKey(now);
    final state = await logs.dayState(day);
    final lastStep = await logs.lastStepAt(day);

    final evaluation = evaluateReminder(
      ReminderInput(
        enabled: true,
        startMinute: hmToMinutes(settings.activeStart),
        endMinute: hmToMinutes(settings.activeEnd),
        intervalMinutes: settings.idleIntervalMinutes,
        now: now,
        lastStepAt: lastStep,
        lastReminderAt: state.lastReminderAt,
        sentToday: state.sentCount,
        dailyLimit: dailyLimit,
        notBefore: settings.updatedAt,
        slack: slack,
      ),
    );
    await trace?.call(
      '${evaluation.decision.name} now=$now lastStep=$lastStep '
      'lastReminder=${state.lastReminderAt} sent=${state.sentCount} '
      'sensor=${snapshot.status.name} delta=${snapshot.delta} '
      'staleFallback=${!sensorOk}',
    );
    if (evaluation.decision != ReminderDecision.notify) {
      return evaluation.decision;
    }

    if (!await hasNotificationPermission()) {
      await logs.addLog(
        logDate: day,
        sentAt: now,
        idleMinutes: evaluation.idleMinutes,
        status: 'suppressed',
        suppressedReason: 'no_permission',
      );
      return ReminderDecision.suppressedNoPermission;
    }

    await showNotification(settings.idleIntervalMinutes);
    await logs.addLog(
      logDate: day,
      sentAt: now,
      idleMinutes: evaluation.idleMinutes,
      status: 'sent',
    );
    return ReminderDecision.notify;
  }
}