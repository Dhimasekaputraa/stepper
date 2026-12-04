import 'package:sqflite/sqflite.dart';

import '../constants.dart';
import '../models/reminder_settings.dart';
import '../models/user_profile.dart';
import '../models/user_settings.dart';

class ProfileRepository {
  ProfileRepository(this._db);

  final Database _db;

  Future<UserProfile?> getProfile() async {
    final rows = await _db.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: [kProfileId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<void> createProfile({
    required UserProfile profile,
    required ReminderSettings reminder,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction((txn) async {
      await txn.insert('user_profile', profile.toMap());
      await txn.insert('user_settings', const UserSettings().toMap());
      await txn.insert('tracker_state', {
        'profile_id': kProfileId,
        'updated_at': now,
      });
      await txn.insert('reminder_settings', reminder.toMap());
    });
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _db.update(
      'user_profile',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [kProfileId],
    );
  }

  Future<UserSettings> getSettings() async {
    final rows = await _db.query(
      'user_settings',
      where: 'profile_id = ?',
      whereArgs: [kProfileId],
      limit: 1,
    );
    if (rows.isEmpty) return const UserSettings();
    return UserSettings.fromMap(rows.first);
  }

  Future<void> saveSettings(UserSettings settings) async {
    await _db.update(
      'user_settings',
      settings.toMap(),
      where: 'profile_id = ?',
      whereArgs: [kProfileId],
    );
  }

  Future<ReminderSettings> getReminder() async {
    final rows = await _db.query(
      'reminder_settings',
      where: 'profile_id = ?',
      whereArgs: [kProfileId],
      limit: 1,
    );
    if (rows.isEmpty) return const ReminderSettings();
    return ReminderSettings.fromMap(rows.first);
  }

  Future<void> saveReminder(ReminderSettings reminder) async {
    await _db.update(
      'reminder_settings',
      reminder.toMap(),
      where: 'profile_id = ?',
      whereArgs: [kProfileId],
    );
  }
}
