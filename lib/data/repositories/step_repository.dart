import 'package:sqflite/sqflite.dart';

import '../../core/formatters.dart';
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
    final key = dateKey(at);
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    await _db.transaction((txn) async {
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
    });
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