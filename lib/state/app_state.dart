import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_config.dart';
import '../core/formatters.dart';
import '../core/retention.dart';
import '../data/database/app_database.dart';
import '../data/models/day_steps.dart';
import '../data/models/reminder_settings.dart';
import '../data/models/user_profile.dart';
import '../data/models/user_settings.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/step_repository.dart';
import '../services/ai_instructor_service.dart';
import '../core/clock.dart';
import '../data/repositories/sqflite_tracker_repository.dart';
import '../services/tracker/foreground_step_recorder.dart';
import '../services/tracker/pedometer_sensor_source.dart';
import '../services/tracker/step_tracker.dart';
import '../services/reminder/reminder_background.dart';
import '../services/reminder/notification_permission.dart';


/// State global: profil, pengaturan, langkah, dan tab aktif.
class AppState extends ChangeNotifier {
  AppState._(this._appDb)
      : profiles = ProfileRepository(_appDb.db),
        steps = StepRepository(_appDb.db) {
    const sensor = PedometerSensorSource();
    stepRecorder = ForegroundStepRecorder(
      sensor: sensor,
      tracker: StepTracker(
        sensor: sensor,
        repository: SqfliteTrackerRepository(_appDb.db),
        clock: const SystemClock(),
      ),
      onRecorded: refreshSteps,
    );
  }

  final AppDatabase _appDb;
  final ProfileRepository profiles;
  final StepRepository steps;
  late final ForegroundStepRecorder stepRecorder;

  Database get database => _appDb.db;

  UserProfile? profile;
  UserSettings settings = const UserSettings();
  ReminderSettings reminder = const ReminderSettings();

  int todaySteps = 0;

  /// Senin sampai Minggu pada minggu berjalan (hari mendatang = 0).
  List<DaySteps> week = const [];

  /// 7 hari sebelum hari ini; dipakai sebagai konteks AI.
  List<DaySteps> previousDays = const [];

  int tabIndex = 0;

  /// Pilihan tema pengguna (Sistem/Terang/Gelap). Disimpan terpisah dari
  /// database di SharedPreferences, jadi tidak perlu migrasi skema.
  ThemeMode themeMode = ThemeMode.system;
  static const String _themeModeKey = 'theme_mode';

  static Future<AppState> create() async {
    final state = AppState._(await AppDatabase.open());
    await state.load();
    return state;
  }

  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themeModeKey);
      themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == saved,
        orElse: () => ThemeMode.system,
      );
    } catch (e) {
      debugPrint('Gagal membaca pilihan tema: $e');
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == themeMode) return;
    themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeModeKey, mode.name);
    } catch (e) {
      debugPrint('Gagal menyimpan pilihan tema: $e');
    }
  }

  Future<void> load() async {
    await _loadThemeMode();
    profile = await profiles.getProfile();
    if (profile != null) {
      settings = await profiles.getSettings();
      reminder = await profiles.getReminder();
      await purgeOldData();
      await _loadSteps();
    }
    notifyListeners();
  }

  /// Pembersihan data lama (retensi 90 hari untuk `step_logs`).
  /// Dijalankan setiap aplikasi dimuat. Kegagalan di sini tidak boleh
  /// menghalangi aplikasi terbuka, jadi error hanya dicatat.
  Future<void> purgeOldData() async {
    try {
      final cutoff = retentionCutoffKey(DateTime.now(), kStepLogRetentionDays);
      final removed = await steps.purgeStepLogsBefore(cutoff);
      if (removed > 0) {
        debugPrint('Pembersihan: $removed catatan step_logs lama dihapus.');
      }
    } catch (e) {
      debugPrint('Pembersihan data lama gagal: $e');
    }
  }

  Future<void> _loadSteps() async {
    final today = dateOnly(DateTime.now());
    final monday = addDays(today, -(today.weekday - 1));
    week = await steps.range(monday, addDays(monday, 6));
    previousDays = await steps.range(addDays(today, -7), addDays(today, -1));
    todaySteps = await steps.stepsOn(today);
  }

  Future<void> refreshSteps() async {
    await _loadSteps();
    notifyListeners();
  }

  /// Rata-rata langkah minggu ini, dihitung dari Senin sampai hari ini.
  int get weekAverage {
    final today = dateOnly(DateTime.now());
    final p = profile;
    final onboarded = p == null
        ? null
        : dateOnly(DateTime.fromMillisecondsSinceEpoch(p.createdAt));

    final elapsed = week.where((d) {
      if (d.date.isAfter(today)) return false;
      if (onboarded != null && d.date.isBefore(onboarded)) return false;
      return true;
    }).toList();

    if (elapsed.isEmpty) return 0;
    final total = elapsed.fold<int>(0, (sum, d) => sum + d.steps);
    return (total / elapsed.length).round();
  }

  void setTab(int index) {
    if (index == tabIndex) return;
    tabIndex = index;
    notifyListeners();
  }


  Future<void> createProfile({
    required String nickname,
    required int age,
    required Gender gender,
    required int heightCm,
    required int weightKg,
    required int stepTarget,
    required int calorieTarget,
    required ReminderSettings reminderSettings, 
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final created = UserProfile(
      nickname: nickname.trim(),
      age: age,
      gender: gender,
      heightCm: heightCm.toDouble(),
      weightKg: weightKg.toDouble(),
      dailyStepTarget: stepTarget,
      dailyCalorieTarget: calorieTarget,
      createdAt: now,
      updatedAt: now,
    );

    await profiles.createProfile(
      profile: created,
      reminder: reminderSettings,
    );
    if (AppConfig.seedDemoData) {
      await _seedDemoSteps(stepTarget);
    }
    await load();
    await ReminderScheduler.apply(reminderSettings);
  }

  Future<void> _seedDemoSteps(int target) async {
    const history = [5200, 4300, 7600, 8200, 3100, 7900];
    final now = DateTime.now();
    for (var i = 0; i < history.length; i++) {
      final daysAgo = history.length - i;
      final at = DateTime(now.year, now.month, now.day - daysAgo, 18);
      await steps.addSteps(
        steps: history[i],
        at: at,
        target: target,
        source: 'demo',
      );
    }
    await steps.addSteps(
      steps: 8621,
      at: now,
      target: target,
      source: 'demo',
    );
  }

  Future<void> updateProfile({
    String? nickname,
    int? age,
    Gender? gender,
    double? heightCm,
    double? weightKg,
    int? dailyStepTarget,
    int? dailyCalorieTarget,
  }) async {
    final current = profile;
    if (current == null) return;

    final updated = current.copyWith(
      nickname: nickname?.trim(),
      age: age,
      gender: gender,
      heightCm: heightCm,
      weightKg: weightKg,
      dailyStepTarget: dailyStepTarget,
      dailyCalorieTarget: dailyCalorieTarget,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await profiles.updateProfile(updated);
    profile = updated;

    if (dailyStepTarget != null) {
      await steps.updateTargetFor(DateTime.now(), dailyStepTarget);
    }
    notifyListeners();
  }

  Future<void> saveReminder(ReminderSettings value) async {
    await profiles.saveReminder(value);
    reminder = value;
    await ReminderScheduler.apply(value);
    notifyListeners();
  }

  Future<void> toggleReminder(BuildContext context) async {
    final nextEnabled = !reminder.reminderEnabled;
    if (nextEnabled) {
      final granted = await ensureNotificationPermission(context);
      if (!granted || !context.mounted) return;
    }
    await saveReminder(
      reminder.copyWith(
        reminderEnabled: nextEnabled,
        activeWindowEnabled: nextEnabled,
      ),
    );
  }

  Future<void> grantAiConsent() async {
    final updated = settings.copyWith(
      aiConsentGiven: true,
      aiConsentAt: DateTime.now().millisecondsSinceEpoch,
    );
    await profiles.saveSettings(updated);
    settings = updated;
    notifyListeners();
  }

  AiContext buildAiContext() {
    return AiContext(
      profile: profile!,
      todaySteps: todaySteps,
      previousDays: previousDays,
      now: DateTime.now(),
    );
  }
}