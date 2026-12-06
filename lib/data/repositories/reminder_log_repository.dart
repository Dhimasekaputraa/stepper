import 'package:sqflite/sqflite.dart';

import '../../services/reminder/reminder_log_store.dart';
import '../constants.dart';

class ReminderLogRepository implements ReminderLogStore {
  ReminderLogRepository(this._db);

  final Database _db;

  @override
  Future<DateTime?> lastStepAt(String logDate) async {
    final rows = await _db.rawQuery(
      'SELECT MAX(logged_at) AS t FROM step_logs '
      "WHERE profile_id = ? AND log_date = ? AND steps > 0 AND source <> 'demo'",
      [kProfileId, logDate],
    );
    final t = (rows.first['t'] as num?)?.toInt();
    return t == null ? null : DateTime.fromMillisecondsSinceEpoch(t);
  }

  @override
  Future<ReminderDayState> dayState(String logDate) async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS c, MAX(sent_at) AS t FROM reminder_logs '
      'WHERE profile_id = ? AND log_date = ?',
      [kProfileId, logDate],
    );
    final count = (rows.first['c'] as num?)?.toInt() ?? 0;
    final t = (rows.first['t'] as num?)?.toInt();
    return ReminderDayState(
      sentCount: count,
      lastReminderAt: t == null ? null : DateTime.fromMillisecondsSinceEpoch(t),
    );
  }

  @override
  Future<void> addLog({
    required String logDate,
    required DateTime sentAt,
    required int idleMinutes,
    required String status,
    String? suppressedReason,
  }) {
    return _db.transaction<void>((txn) async {
      final rows = await txn.rawQuery(
        'SELECT COUNT(*) AS c FROM reminder_logs '
        'WHERE profile_id = ? AND log_date = ?',
        [kProfileId, logDate],
      );
      final next = ((rows.first['c'] as num?)?.toInt() ?? 0) + 1;
      if (next > 8) return; // CHECK sequence_no BETWEEN 1 AND 8

      await txn.insert('reminder_logs', {
        'profile_id': kProfileId,
        'log_date': logDate,
        'sequence_no': next,
        'sent_at': sentAt.millisecondsSinceEpoch,
        'idle_minutes': idleMinutes,
        'status': status,
        'suppressed_reason': suppressedReason,
      });
    });
  }
}
