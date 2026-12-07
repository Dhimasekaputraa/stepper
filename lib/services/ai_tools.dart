import '../core/calculations.dart';
import '../core/formatters.dart';
import '../data/constants.dart';
import '../data/models/day_steps.dart';
import '../data/models/step_target_proposal.dart';
import '../data/models/user_profile.dart';

/// Memuat langkah per hari dari [from] sampai [to] (inklusif), satu entri per
/// hari. Diisi `StepRepository.range` di aplikasi, atau data palsu di tes.
typedef StepRangeLoader = Future<List<DaySteps>> Function(
  DateTime from,
  DateTime to,
);

/// Nama fungsi yang dikenal Stevi.
class AiToolNames {
  AiToolNames._();

  static const String getUserProfileGoal = 'get_user_profile_goal';
  static const String getTodaySteps = 'get_today_steps';
  static const String getStepsByDateRange = 'get_steps_by_date_range';
  static const String getWeeklySummary = 'get_weekly_summary';
  static const String getWeeklyAverages = 'get_weekly_averages';
  static const String proposeStepTarget = 'propose_step_target';
}

/// Deklarasi fungsi untuk Gemini (`tools[0].functionDeclarations`).
///
/// Lima fungsi pertama read-only (Lampiran SRS). `propose_step_target` TIDAK
/// mengubah apa pun: ia hanya membuat usulan yang harus dikonfirmasi pengguna.
class AiToolDeclarations {
  AiToolDeclarations._();

  static const List<Map<String, Object?>> all = [
    {
      'name': AiToolNames.getUserProfileGoal,
      'description':
          'Mengambil profil dan target pengguna: nama panggilan, target '
          'langkah harian, target kalori harian, usia, jenis kelamin, '
          'tinggi, dan berat badan.',
    },
    {
      'name': AiToolNames.getTodaySteps,
      'description':
          'Mengambil langkah hari ini (sampai saat ini, hari belum selesai): '
          'jumlah langkah, target, persentase, sisa langkah, jarak (km) '
          'dan kalori (kkal) perkiraan.',
    },
    {
      'name': AiToolNames.getStepsByDateRange,
      'description':
          'Mengambil langkah per hari untuk rentang tanggal tertentu (maksimal '
          '62 hari), beserta total dan rata-rata per hari.',
      'parameters': {
        'type': 'object',
        'properties': {
          'start_date': {
            'type': 'string',
            'description': 'Tanggal awal, format YYYY-MM-DD (waktu lokal).',
          },
          'end_date': {
            'type': 'string',
            'description':
                'Tanggal akhir, format YYYY-MM-DD, tidak lebih awal dari '
                'start_date.',
          },
        },
        'required': ['start_date', 'end_date'],
      },
    },
    {
      'name': AiToolNames.getWeeklySummary,
      'description':
          'Mengambil ringkasan satu minggu (Senin sampai Minggu): total, '
          'rata-rata per hari hanya atas hari yang sudah berjalan, jumlah '
          'hari target tercapai, hari terbaik dan terendah, serta rincian '
          'per hari.',
      'parameters': {
        'type': 'object',
        'properties': {
          'week_offset': {
            'type': 'integer',
            'description':
                '0 = minggu ini, -1 = minggu lalu, dan seterusnya sampai -52. '
                'Jika dikosongkan dianggap 0.',
          },
        },
      },
    },
    {
      'name': AiToolNames.getWeeklyAverages,
      'description':
          'Mengambil rata-rata langkah per hari untuk beberapa minggu '
          'terakhir (terbaru lebih dulu), untuk melihat tren.',
      'parameters': {
        'type': 'object',
        'properties': {
          'num_weeks': {
            'type': 'integer',
            'description': 'Jumlah minggu, 1 sampai 12. Default 4.',
          },
        },
      },
    },
    {
      'name': AiToolNames.proposeStepTarget,
      'description':
          'Mengusulkan target langkah harian yang baru kepada pengguna. '
          'Fungsi ini TIDAK mengubah target: aplikasi menampilkan kartu '
          'konfirmasi dan target baru hanya berlaku jika pengguna menekan '
          '"Terapkan". Panggil hanya saat pengguna meminta rekomendasi '
          'penyesuaian target, dan paling banyak sekali per jawaban.',
      'parameters': {
        'type': 'object',
        'properties': {
          'new_target': {
            'type': 'integer',
            'description':
                'Target langkah harian yang diusulkan. Harus kelipatan 500 '
                'dan antara 5000 sampai 20000.',
          },
          'reason': {
            'type': 'string',
            'description':
                'Alasan singkat (satu-dua kalimat, bahasa Indonesia) yang '
                'akan ditampilkan kepada pengguna di kartu konfirmasi.',
          },
        },
        'required': ['new_target', 'reason'],
      },
    },
  ];
}

/// Hasil menjalankan satu fungsi.
class AiToolOutcome {
  const AiToolOutcome(this.response);

  /// Objek JSON yang dikirim kembali ke Gemini sebagai `functionResponse`.
  final Map<String, Object?> response;
}

/// Menjalankan fungsi yang diminta Gemini terhadap data lokal.
///
/// Fungsi TIDAK pernah melempar pengecualian: argumen yang tidak valid
/// dikembalikan sebagai `{"error": {"code": ..., "message": ...}}` supaya
/// model dapat memperbaiki panggilannya (Lampiran SRS).
///
/// Satu instance dipakai untuk satu pertanyaan pengguna.
class AiToolExecutor {
  AiToolExecutor({
    required this.profile,
    required this.loadRange,
    required this.now,
  });

  final UserProfile profile;
  final StepRangeLoader loadRange;
  final DateTime now;

  static const int maxRangeDays = 62;
  static const int maxWeeklyAverages = 12;
  static const int minWeekOffset = -52;
  static const int stepTargetGranularity = 500;
  static const int maxReasonLength = 240;

  StepTargetProposal? _proposal;

  /// Usulan terakhir yang valid pada pertanyaan ini (null jika tidak ada).
  StepTargetProposal? get proposal => _proposal;

  DateTime get _today => dateOnly(now);

  /// Hari pertama data valid (hari profil dibuat). Hari sebelumnya bukan
  /// "0 langkah", melainkan belum dilacak (BR-09).
  DateTime get _dataStart =>
      dateOnly(DateTime.fromMillisecondsSinceEpoch(profile.createdAt));

  Future<AiToolOutcome> execute(String name, Map<String, Object?> args) async {
    try {
      switch (name) {
        case AiToolNames.getUserProfileGoal:
          return AiToolOutcome(_profileGoal());
        case AiToolNames.getTodaySteps:
          return AiToolOutcome(await _todaySteps());
        case AiToolNames.getStepsByDateRange:
          return AiToolOutcome(await _stepsByDateRange(args));
        case AiToolNames.getWeeklySummary:
          return AiToolOutcome(await _weeklySummary(args));
        case AiToolNames.getWeeklyAverages:
          return AiToolOutcome(await _weeklyAverages(args));
        case AiToolNames.proposeStepTarget:
          return AiToolOutcome(_proposeStepTarget(args));
        default:
          return AiToolOutcome(
            _error('unknown_function', 'Fungsi "$name" tidak tersedia.'),
          );
      }
    } catch (_) {
      return AiToolOutcome(
        _error('internal_error', 'Terjadi kesalahan saat membaca data.'),
      );
    }
  }

  // ---------------------------------------------------------------- fungsi

  Map<String, Object?> _profileGoal() => {
    'nickname': profile.nickname,
    'daily_step_target': profile.dailyStepTarget,
    'daily_calorie_target': profile.dailyCalorieTarget,
    'age': profile.age,
    'gender': profile.gender.label,
    'height_cm': profile.heightCm.round(),
    'weight_kg': profile.weightKg.round(),
  };

  Future<Map<String, Object?>> _todaySteps() async {
    final days = await loadRange(_today, _today);
    final steps = days.isEmpty ? 0 : days.first.steps;
    final target = profile.dailyStepTarget;
    final remaining = target - steps;
    return {
      'date': dateKey(_today),
      'weekday': kWeekdayLong[_today.weekday - 1],
      'steps': steps,
      'target': target,
      'percent': target <= 0 ? 0 : (steps * 100 / target).round(),
      'remaining': remaining < 0 ? 0 : remaining,
      'distance_km': _km(steps),
      'calories_kcal': _kcal(steps),
      'calorie_target': profile.dailyCalorieTarget,
      'note': 'Hari ini belum selesai; angka bisa bertambah.',
    };
  }

  Future<Map<String, Object?>> _stepsByDateRange(
    Map<String, Object?> args,
  ) async {
    final start = _parseDate(args['start_date']);
    final end = _parseDate(args['end_date']);
    if (start == null || end == null) {
      return _error(
        'invalid_argument',
        'start_date dan end_date wajib berformat YYYY-MM-DD, contoh 2026-12-01.',
      );
    }
    if (end.isBefore(start)) {
      return _error(
        'invalid_range',
        'end_date tidak boleh sebelum start_date.',
      );
    }
    if (start.isAfter(_today)) {
      return _error(
        'date_in_future',
        'start_date (${dateKey(start)}) sudah melewati hari ini '
            '(${dateKey(_today)}); belum ada data.',
      );
    }
    if (end.difference(start).inDays + 1 > maxRangeDays) {
      return _error(
        'range_too_long',
        'Rentang maksimal $maxRangeDays hari. Perkecil rentangnya.',
      );
    }

    final clamped = end.isAfter(_today);
    final effectiveEnd = clamped ? _today : end;
    final days = await loadRange(start, effectiveEnd);

    final tracked = days.where(_isTracked).toList();
    final total = tracked.fold<int>(0, (sum, d) => sum + d.steps);
    return {
      'days': [for (final d in days) _dayJson(d)],
      'total_steps': total,
      'avg_per_day': tracked.isEmpty ? 0 : (total / tracked.length).round(),
      'tracked_days': tracked.length,
      if (clamped)
        'note':
            'end_date melewati hari ini dan dipotong sampai '
            '${dateKey(_today)}.',
    };
  }

  Future<Map<String, Object?>> _weeklySummary(Map<String, Object?> args) async {
    final offset = _readInt(args['week_offset'], fallback: 0);
    if (offset == null) {
      return _error(
        'invalid_argument',
        'week_offset harus bilangan bulat: 0 (minggu ini), -1 (minggu lalu), ...',
      );
    }
    if (offset > 0 || offset < minWeekOffset) {
      return _error(
        'invalid_argument',
        'week_offset harus antara $minWeekOffset sampai 0.',
      );
    }

    final monday = _mondayOf(_today, offset);
    final sunday = addDays(monday, 6);
    final days = await loadRange(monday, sunday);
    final tracked = days.where(_isTracked).toList();
    final total = tracked.fold<int>(0, (sum, d) => sum + d.steps);

    DaySteps? best;
    DaySteps? lowest;
    for (final d in tracked) {
      if (best == null || d.steps > best.steps) best = d;
      if (lowest == null || d.steps < lowest.steps) lowest = d;
    }

    return {
      'week_start': dateKey(monday),
      'week_end': dateKey(sunday),
      'is_current_week': offset == 0,
      'days_elapsed': tracked.length,
      'total_steps': total,
      'avg_per_day': tracked.isEmpty ? 0 : (total / tracked.length).round(),
      'days_target_reached': tracked.where(_reached).length,
      'total_distance_km': _km(total),
      'total_calories_kcal': _kcal(total),
      'best_day': best == null
          ? null
          : {'date': dateKey(best.date), 'steps': best.steps},
      'lowest_day': lowest == null
          ? null
          : {'date': dateKey(lowest.date), 'steps': lowest.steps},
      'days': [for (final d in days) _dayJson(d)],
    };
  }

  Future<Map<String, Object?>> _weeklyAverages(
    Map<String, Object?> args,
  ) async {
    final n = _readInt(args['num_weeks'], fallback: 4);
    if (n == null || n < 1 || n > maxWeeklyAverages) {
      return _error(
        'invalid_argument',
        'num_weeks harus bilangan bulat 1 sampai $maxWeeklyAverages.',
      );
    }

    final oldestMonday = _mondayOf(_today, -(n - 1));
    final all = await loadRange(oldestMonday, _today);
    final byDate = {for (final d in all) dateKey(d.date): d};

    final weeks = <Map<String, Object?>>[];
    for (var i = 0; i < n; i++) {
      final monday = _mondayOf(_today, -i);
      final tracked = <DaySteps>[];
      for (var k = 0; k < 7; k++) {
        final day = addDays(monday, k);
        final entry = byDate[dateKey(day)];
        if (entry != null && _isTracked(entry)) tracked.add(entry);
      }
      final total = tracked.fold<int>(0, (sum, d) => sum + d.steps);
      weeks.add({
        'week_start': dateKey(monday),
        'days_elapsed': tracked.length,
        'total_steps': total,
        'avg_per_day': tracked.isEmpty ? 0 : (total / tracked.length).round(),
        'days_target_reached': tracked.where(_reached).length,
      });
    }
    return {'weeks': weeks};
  }

  Map<String, Object?> _proposeStepTarget(Map<String, Object?> args) {
    final target = _readInt(args['new_target']);
    if (target == null) {
      return _error(
        'invalid_argument',
        'new_target wajib bilangan bulat (contoh 11000).',
      );
    }
    if (target < Limits.stepTargetMin || target > Limits.stepTargetMax) {
      return _error(
        'out_of_range',
        'new_target harus antara ${Limits.stepTargetMin} sampai '
            '${Limits.stepTargetMax} langkah.',
      );
    }
    if (target % stepTargetGranularity != 0) {
      return _error(
        'invalid_step',
        'new_target harus kelipatan $stepTargetGranularity '
            '(contoh 10500 atau 11000).',
      );
    }
    if (target == profile.dailyStepTarget) {
      return _error(
        'same_as_current',
        'new_target sama dengan target saat ini (${profile.dailyStepTarget}). '
            'Tidak perlu usulan perubahan.',
      );
    }

    final rawReason = args['reason'];
    final reason = rawReason is String ? rawReason.trim() : '';
    if (reason.isEmpty) {
      return _error(
        'invalid_argument',
        'reason wajib diisi dengan alasan singkat.',
      );
    }

    _proposal = StepTargetProposal(
      currentTarget: profile.dailyStepTarget,
      proposedTarget: target,
      reason: reason.length > maxReasonLength
          ? '${reason.substring(0, maxReasonLength - 1).trimRight()}…'
          : reason,
      createdAt: now,
    );

    return {
      'status': 'pending_user_confirmation',
      'applied': false,
      'current_target': profile.dailyStepTarget,
      'proposed_target': target,
      'message':
          'Usulan sudah ditampilkan kepada pengguna sebagai kartu '
          'konfirmasi. Target BELUM berubah dan baru berubah jika '
          'pengguna menekan "Terapkan". Jelaskan usulanmu, jangan '
          'menyatakan target sudah diubah.',
    };
  }

  // ---------------------------------------------------------------- helper

  Map<String, Object?> _dayJson(DaySteps d) {
    final tracked = _isTracked(d);
    final target = d.target > 0 ? d.target : profile.dailyStepTarget;
    return {
      'date': dateKey(d.date),
      'weekday': kWeekdayLong[d.date.weekday - 1],
      'steps': d.steps,
      'target': target,
      'target_reached': tracked && d.steps > 0 && d.steps >= target,
      'distance_km': _km(d.steps),
      'calories_kcal': _kcal(d.steps),
      'tracked': tracked,
    };
  }

  /// Hari sudah berjalan dan terjadi setelah aplikasi dipakai.
  bool _isTracked(DaySteps d) {
    final day = dateOnly(d.date);
    return !day.isAfter(_today) && !day.isBefore(_dataStart);
  }

  bool _reached(DaySteps d) {
    final target = d.target > 0 ? d.target : profile.dailyStepTarget;
    return d.steps > 0 && d.steps >= target;
  }

  double _km(int steps) {
    final km = distanceKm(steps, profile.heightCm, profile.gender);
    return double.parse(km.toStringAsFixed(2));
  }

  int _kcal(int steps) => estimateCalories(
    steps,
    profile.heightCm,
    profile.weightKg,
    profile.gender,
  );

  /// Senin dari minggu yang berjarak [weekOffset] minggu dari [day].
  static DateTime _mondayOf(DateTime day, int weekOffset) {
    final monday = addDays(day, -(day.weekday - 1));
    return addDays(monday, weekOffset * 7);
  }

  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Mengurai `YYYY-MM-DD` secara ketat (menolak tanggal yang tidak ada).
  static DateTime? _parseDate(Object? raw) {
    if (raw is! String) return null;
    final text = raw.trim();
    if (!_datePattern.hasMatch(text)) return null;
    final y = int.parse(text.substring(0, 4));
    final m = int.parse(text.substring(5, 7));
    final d = int.parse(text.substring(8, 10));
    final parsed = DateTime(y, m, d);
    return dateKey(parsed) == text ? parsed : null;
  }

  /// Membaca bilangan bulat dari JSON (int, atau double bernilai bulat).
  /// Mengembalikan [fallback] bila [raw] null, dan null bila tidak valid.
  static int? _readInt(Object? raw, {int? fallback}) {
    if (raw == null) return fallback;
    if (raw is int) return raw;
    if (raw is double && raw.isFinite && raw == raw.roundToDouble()) {
      return raw.toInt();
    }
    return null;
  }

  static Map<String, Object?> _error(String code, String message) => {
    'error': {'code': code, 'message': message},
  };
}
