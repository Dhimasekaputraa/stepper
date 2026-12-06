import '../data/models/reminder_settings.dart';


class StepDelta {
  const StepDelta({
    required this.steps,
    required this.isBaseline,
    required this.rebooted,
  });

  final int steps;
  final bool isBaseline;
  final bool rebooted;
}


StepDelta computeStepDelta({
  required int? lastTotal,
  required int currentTotal,
}) {
  if (lastTotal == null) {
    return const StepDelta(steps: 0, isBaseline: true, rebooted: false);
  }
  if (currentTotal >= lastTotal) {
    return StepDelta(
      steps: currentTotal - lastTotal,
      isBaseline: false,
      rebooted: false,
    );
  }
  return StepDelta(steps: currentTotal, isBaseline: false, rebooted: true);
}


const int kMinWindowMinutes = 30;

int minutesOfDay(String hm) {
  final parts = hm.split(':');
  final hour = int.tryParse(parts.first) ?? 0;
  final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  return hour * 60 + minute;
}

String? validateActiveWindow(String start, String end) {
  final s = minutesOfDay(start);
  final e = minutesOfDay(end);
  if (e <= s) return 'Jam selesai harus setelah jam mulai.';
  if (e - s < kMinWindowMinutes) {
    return 'Rentang waktu minimal $kMinWindowMinutes menit.';
  }
  return null;
}

bool isWithinActiveWindow(String start, String end, DateTime now) {
  final minutes = now.hour * 60 + now.minute;
  return minutes >= minutesOfDay(start) && minutes < minutesOfDay(end);
}

bool shouldMonitor(ReminderSettings r, DateTime now) =>
    r.activeWindowEnabled && isWithinActiveWindow(r.activeStart, r.activeEnd, now);
