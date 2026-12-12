import 'package:sqflite/sqflite.dart';

import '../../services/tracker/tracker_repository.dart';
import '../constants.dart';

/// Implementasi TrackerRepository di atas skema sqflite milik AppDatabase.
class SqfliteTrackerRepository implements TrackerRepository {
  SqfliteTrackerRepository(this._db);

  final Database _db;

  @override
  Future<TrackerSnapshot?> getState() async {
    final rows = await _db.query(
      'tracker_state',
      where: 'profile_id = ?',
      whereArgs: [kProfileId],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return TrackerSnapshot(
        lastSensorTotal: (rows.first['last_sensor_total'] as num?)?.toInt(),
      );
    }

    // Belum ada baris tracker_state: buat bila profil sudah ada, supaya
    // tidak bergantung pada ProfileRepository.createProfile.
    final profile = await _db.query(
      'user_profile',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [kProfileId],
      limit: 1,
    );
    if (profile.isEmpty) return null; // onboarding belum selesai

    await _db.insert(
      'tracker_state',
      {
        'profile_id': kProfileId,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return const TrackerSnapshot(lastSensorTotal: null);
  }

  /// Satu transaksi (FR-TRK-03): tracker_state, step_logs (digabung per
  /// menit), daily_summaries.
  /// Kolom step_logs.source hanya menerima 'sensor' / 'manual' / 'demo',
  /// jadi parameter [source] dari tracker dipetakan ke 'sensor'.
  @override
  Future<void> saveReading({
    required int sensorTotal,
    required int delta,
    required DateTime at,
    required String logDate,
    required String source,
  }) {
    final nowMs = at.millisecondsSinceEpoch;

    return _db.transaction<void>((txn) async {
      await txn.update(
        'tracker_state',
        {
          'last_sensor_total': sensorTotal,
          'last_read_at': nowMs,
          'updated_at': nowMs,
        },
        where: 'profile_id = ?',
        whereArgs: [kProfileId],
      );

      if (delta <= 0) return;

      // Langkah digabung per menit (FR-TRK-06): satu baris step_logs untuk
      // setiap menit yang ada langkahnya, bukan satu baris per pembacaan.
      // Tanpa ini, pembacaan yang sering membuat tabel cepat membengkak.
      final minuteStart =
          DateTime(at.year, at.month, at.day, at.hour, at.minute)
              .millisecondsSinceEpoch;
      final sameMinute = await txn.query(
        'step_logs',
        columns: ['id', 'steps'],
        where: "profile_id = ? AND log_date = ? AND source = 'sensor' "
            'AND logged_at >= ?',
        whereArgs: [kProfileId, logDate, minuteStart],
        orderBy: 'logged_at DESC',
        limit: 1,
      );

      if (sameMinute.isEmpty) {
        await txn.insert('step_logs', {
          'profile_id': kProfileId,
          'logged_at': nowMs,
          'log_date': logDate,
          'steps': delta,
          'sensor_total': sensorTotal,
          'source': 'sensor',
        });
      } else {
        final row = sameMinute.first;
        await txn.update(
          'step_logs',
          {
            'steps': (row['steps'] as num).toInt() + delta,
            'sensor_total': sensorTotal,
            'logged_at': nowMs, // waktu langkah terakhir pada menit ini
          },
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      }

      final existing = await txn.query(
        'daily_summaries',
        columns: ['total_steps'],
        where: 'profile_id = ? AND summary_date = ?',
        whereArgs: [kProfileId, logDate],
        limit: 1,
      );

      if (existing.isEmpty) {
        // Hari baru: simpan target yang berlaku saat ini (BR-06).
        final profile = await txn.query(
          'user_profile',
          columns: ['daily_step_target'],
          where: 'id = ?',
          whereArgs: [kProfileId],
          limit: 1,
        );
        final target = profile.isEmpty
            ? 10000
            : (profile.first['daily_step_target'] as num).toInt();
        await txn.insert('daily_summaries', {
          'profile_id': kProfileId,
          'summary_date': logDate,
          'total_steps': delta,
          'target_steps': target,
          'updated_at': nowMs,
        });
      } else {
        final current = (existing.first['total_steps'] as num).toInt();
        await txn.update(
          'daily_summaries',
          {'total_steps': current + delta, 'updated_at': nowMs},
          where: 'profile_id = ? AND summary_date = ?',
          whereArgs: [kProfileId, logDate],
        );
      }
    });
  }
}
