import '../../../core/clock.dart';

class WeekDay {
  const WeekDay({
    required this.date,
    required this.steps,
    required this.counted,
    required this.isToday,
  });

  final DateTime date;
  final int steps;

  /// True bila hari ini ikut dihitung: sudah berjalan dan tidak sebelum
  /// tanggal onboarding (BR-09). Hari mendatang tidak ditampilkan di grafik.
  final bool counted;
  final bool isToday;
}

class WeekSummary {
  const WeekSummary({
    required this.days,
    required this.daysElapsed,
    required this.totalSteps,
    required this.avgPerDay,
  });

  /// Selalu 7 hari, Senin sampai Minggu (BR-07).
  final List<WeekDay> days;
  final int daysElapsed;
  final int totalSteps;
  final int avgPerDay;
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Senin pada minggu yang memuat [d].
DateTime mondayOf(DateTime d) {
  final day = dateOnly(d);
  return DateTime(day.year, day.month, day.day - (day.weekday - 1));
}

DateTime sundayOf(DateTime d) {
  final monday = mondayOf(d);
  return DateTime(monday.year, monday.month, monday.day + 6);
}

/// Menyusun rekap minggu berjalan (Senin-Minggu) sesuai BR-09:
/// - hari sebelum tanggal onboarding tidak dihitung,
/// - hari yang sudah berjalan tanpa catatan dihitung 0,
/// - rata-rata dibagi days_elapsed, bukan 7.
WeekSummary buildWeek({
  required DateTime today,
  required DateTime onboardingDate,
  required Map<String, int> stepsByDate,
}) {
  final todayDay = dateOnly(today);
  final startDay = dateOnly(onboardingDate);
  final monday = mondayOf(today);

  final days = <WeekDay>[];
  var elapsed = 0;
  var total = 0;

  for (var i = 0; i < 7; i++) {
    final date = DateTime(monday.year, monday.month, monday.day + i);
    final counted = !date.isBefore(startDay) && !date.isAfter(todayDay);
    final steps = counted ? (stepsByDate[toLogDate(date)] ?? 0) : 0;
    if (counted) {
      elapsed++;
      total += steps;
    }
    days.add(WeekDay(
      date: date,
      steps: steps,
      counted: counted,
      isToday: date == todayDay,
    ));
  }

  return WeekSummary(
    days: days,
    daysElapsed: elapsed,
    totalSteps: total,
    avgPerDay: elapsed == 0 ? 0 : (total / elapsed).round(),
  );
}
