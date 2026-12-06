import 'package:sqflite/sqflite.dart';

import '../../core/formatters.dart';
import '../../tracking/tracking_logic.dart';
import '../constants.dart';
import '../models/day_steps.dart';

class StepRepository {
  StepRepository(this._db);

  final Database _db;

  Future<int> stepsOn(DateTime day) async {
    final rows = await _db.query(
      'daily_summaries',
      columns: ['total_steps'],
      where: 'profile_id = ? AND summary_date = ?',
      whereArgs: [kProfileId, dateKey(day)],
      limit: 1,
    );
    if (rows.isEmpty) return 0;
    return (rows.first['total_steps'] as num).toInt();
  }

  Future<List<DaySteps>> range(DateTime from, DateTime to) async {
    final rows = await _db.query(
      'daily_summaries',
      where: 'profile_id = ? AND summary_date >= ? AND summary_date <= ?',
      whereArgs: [kProfileId, dateKey(from), dateKey(to)],
    );
    final byDate = <String, Map<String, Object?>>{};
    for (final row in rows) {
      byDate[row['summary_date'] as String] = row;
    }

    final result = <DaySteps>[];
    var day = dateOnly(from);
    final last = dateOnly(to);
    while (!day.isAfter(last)) {
      final row = byDate[dateKey(day)];
      result.add(
        DaySteps(
          date: day,
          steps: row == null ? 0 : (row['total_steps'] as num).toInt(),
          target: row == null ? 0 : (row['target_steps'] as num).toInt(),
        ),
      );
      day = addDays(day, 1);
    }
    return result;
  }

  Future<void> addSteps({
    required int steps,
    required DateTime at,
    required int target,
    String source = 'manual',
    int sensorTotal = 0,
  }) async {
    if (steps <= 0) return;
    await _db.transaction((txn) {
      return _insertSteps(
        txn,
        steps: steps,
        at: at,
        target: target,
        source: source,
        sensorTotal: sensorTotal,
      );
    });
  }

  Future<StepDelta> recordSensorReading({
    required int sensorTotal,
    required DateTime at,
  }) {
    return _db.transaction((txn) async {
      final profile = await txn.query(
        'user_profile',
        columns: ['daily_step_target'],
        where: 'id = ?',
        whereArgs: [kProfileId],
        limit: 1,
      );
      if (profile.isEmpty) {
        return const StepDelta(steps: 0, isBaseline: false, rebooted: false);
      }
      final target = (profile.first['daily_step_target'] as num).toInt();

      final state = await txn.query(
        'tracker_state',
        columns: ['last_sensor_total'],
        where: 'profile_id = ?',
        whereArgs: [kProfileId],
        limit: 1,
      );
      final lastTotal = state.isEmpty
          ? null
          : (state.first['last_sensor_total'] as num?)?.toInt();

      final delta = computeStepDelta(
        lastTotal: lastTotal,
        currentTotal: sensorTotal,
      );

      if (delta.steps > 0) {
        await _insertSteps(
          txn,
          steps: delta.steps,
          at: at,
          target: target,
          source: 'sensor',
          sensorTotal: sensorTotal,
        );
      }

      await txn.update(
        'tracker_state',
        {
          'last_sensor_total': sensorTotal,
          'last_read_at': at.millisecondsSinceEpoch,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'profile_id = ?',
        whereArgs: [kProfileId],
      );
      return delta;
    });
  }

  Future<void> _insertSteps(
    Transaction txn, {
    required int steps,
    required DateTime at,
    required int target,
    required String source,
    required int sensorTotal,
  }) async {
    final key = dateKey(at);
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    await txn.insert('step_logs', {
      'profile_id': kProfileId,
      'logged_at': at.millisecondsSinceEpoch,
      'log_date': key,
      'steps': steps,
      'sensor_total': sensorTotal,
      'source': source,
    });

    final rows = await txn.query(
      'daily_summaries',
      columns: ['total_steps'],
      where: 'profile_id = ? AND summary_date = ?',
      whereArgs: [kProfileId, key],
      limit: 1,
    );
    if (rows.isEmpty) {
      await txn.insert('daily_summaries', {
        'profile_id': kProfileId,
        'summary_date': key,
        'total_steps': steps,
        'target_steps': target,
        'updated_at': nowMs,
      });
    } else {
      final current = (rows.first['total_steps'] as num).toInt();
      await txn.update(
        'daily_summaries',
        {
          'total_steps': current + steps,
          'target_steps': target,
          'updated_at': nowMs,
        },
        where: 'profile_id = ? AND summary_date = ?',
        whereArgs: [kProfileId, key],
      );
    }
  }

  Future<void> updateTargetFor(DateTime day, int target) async {
    await _db.update(
      'daily_summaries',
      {
        'target_steps': target,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'profile_id = ? AND summary_date = ?',
      whereArgs: [kProfileId, dateKey(day)],
    );
  }

  Future<int> purgeStepLogsBefore(String cutoffKey) {
    return _db.delete(
      'step_logs',
      where: 'profile_id = ? AND log_date < ?',
      whereArgs: [kProfileId, cutoffKey],
    );
  }
}