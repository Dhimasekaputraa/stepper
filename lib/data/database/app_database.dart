import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';


class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const String _fileName = 'stepper.db';
  static const int _version = 1;

  static Future<AppDatabase> open() async {
    final dir = await getDatabasesPath();
    final database = await openDatabase(
      p.join(dir, _fileName),
      version: _version,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
    return AppDatabase._(database);
  }

  static Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    for (final statement in _schema) {
      batch.execute(statement);
    }
    await batch.commit(noResult: true);
  }

  static const List<String> _schema = [
    '''
    CREATE TABLE user_profile (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      nickname TEXT NOT NULL,
      age INTEGER NOT NULL,
      gender TEXT NOT NULL CHECK (gender IN ('laki_laki', 'perempuan')),
      height_cm REAL NOT NULL,
      weight_kg REAL NOT NULL,
      daily_step_target INTEGER NOT NULL DEFAULT 10000,
      daily_calorie_target INTEGER NOT NULL DEFAULT 550,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )''',

    '''
    CREATE TABLE user_settings (
      profile_id INTEGER PRIMARY KEY
        REFERENCES user_profile(id) ON DELETE CASCADE,
      ai_consent_given INTEGER NOT NULL DEFAULT 0,
      ai_consent_at INTEGER,
      weekly_summary_enabled INTEGER NOT NULL DEFAULT 0,
      weekly_summary_time TEXT,
      bell_hint_seen INTEGER NOT NULL DEFAULT 0,
      updated_at INTEGER NOT NULL
    )''',

    '''
    CREATE TABLE tracker_state (
      profile_id INTEGER PRIMARY KEY
        REFERENCES user_profile(id) ON DELETE CASCADE,
      last_sensor_total INTEGER,
      last_read_at INTEGER,
      updated_at INTEGER NOT NULL
    )''',

    '''
    CREATE TABLE step_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      profile_id INTEGER NOT NULL
        REFERENCES user_profile(id) ON DELETE CASCADE,
      logged_at INTEGER NOT NULL,
      log_date TEXT NOT NULL,
      steps INTEGER NOT NULL,
      sensor_total INTEGER NOT NULL DEFAULT 0,
      source TEXT NOT NULL DEFAULT 'sensor'
        CHECK (source IN ('sensor', 'manual', 'demo'))
    )''',
      'CREATE INDEX idx_step_logs_date ON step_logs(profile_id, log_date)',
    
    '''
    CREATE TABLE daily_summaries (
      profile_id INTEGER NOT NULL
        REFERENCES user_profile(id) ON DELETE CASCADE,
      summary_date TEXT NOT NULL,
      total_steps INTEGER NOT NULL DEFAULT 0,
      target_steps INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (profile_id, summary_date)
    )''',

      
    '''
    CREATE TABLE reminder_settings (
      profile_id INTEGER PRIMARY KEY
        REFERENCES user_profile(id) ON DELETE CASCADE,
      reminder_enabled INTEGER NOT NULL DEFAULT 0,
      idle_interval_minutes INTEGER NOT NULL DEFAULT 60
        CHECK (idle_interval_minutes BETWEEN 15 AND 120),
      active_window_enabled INTEGER NOT NULL DEFAULT 0,
      active_start TEXT NOT NULL DEFAULT '05:00',
      active_end TEXT NOT NULL DEFAULT '20:00',
      updated_at INTEGER NOT NULL
    )''',

    '''
    CREATE TABLE reminder_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      profile_id INTEGER NOT NULL
        REFERENCES user_profile(id) ON DELETE CASCADE,
      log_date TEXT NOT NULL,
      sequence_no INTEGER NOT NULL CHECK (sequence_no BETWEEN 1 AND 8),
      sent_at INTEGER NOT NULL,
      idle_minutes INTEGER NOT NULL,
      status TEXT NOT NULL CHECK (status IN ('sent', 'snoozed', 'suppressed')),
      snooze_until INTEGER,
      suppressed_reason TEXT,
      UNIQUE (profile_id, log_date, sequence_no)
    )''',

    '''
    CREATE TABLE chat_sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      profile_id INTEGER NOT NULL
        REFERENCES user_profile(id) ON DELETE CASCADE,
      title TEXT NOT NULL,
      session_type TEXT NOT NULL DEFAULT 'chat'
        CHECK (session_type IN ('chat', 'weekly_summary')),
      week_start_date TEXT,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      UNIQUE (profile_id, session_type, week_start_date)
    )''',

    '''
    CREATE TABLE chat_messages (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      session_id INTEGER NOT NULL
        REFERENCES chat_sessions(id) ON DELETE CASCADE,
      role TEXT NOT NULL CHECK (role IN ('user', 'model')),
      content TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'sent' CHECK (status IN ('sent', 'failed')),
      created_at INTEGER NOT NULL
    )''',
    'CREATE INDEX idx_chat_messages_session ON chat_messages(session_id, id)',
  ];
}
