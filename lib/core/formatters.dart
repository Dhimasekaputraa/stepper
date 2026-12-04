const List<String> kWeekdayShort = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const List<String> kWeekdayLong = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const List<String> kMonthShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String two(int n) => n.toString().padLeft(2, '0');

String formatInt(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}


String formatDecimal(double value, {int digits = 1}) =>
    value.toStringAsFixed(digits).replaceAll('.', ',');

int clampInt(int value, int lo, int hi) {
  if (value < lo) return lo;
  if (value > hi) return hi;
  return value;
}

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String formatClock(DateTime d) => '${two(d.hour)}.${two(d.minute)}';

String formatHm(String hhmm) => hhmm.replaceAll(':', '.');

String hmFromParts(int hour, int minute) => '${two(hour)}:${two(minute)}';

String timeZoneLabel(DateTime d) {
  final offset = d.timeZoneOffset;
  if (offset.inMinutes % 60 == 0) {
    switch (offset.inHours) {
      case 7:
        return 'WIB';
      case 8:
        return 'WITA';
      case 9:
        return 'WIT';
    }
  }
  final sign = offset.isNegative ? '-' : '+';
  final h = offset.inHours.abs();
  final m = offset.inMinutes.abs() % 60;
  return m == 0 ? 'UTC$sign$h' : 'UTC$sign$h:${two(m)}';
}

String formatShortDate(DateTime d) =>
    '${kWeekdayShort[d.weekday - 1]}, ${d.day} ${kMonthShort[d.month - 1]}';

String formatFullNow(DateTime d) =>
    '${kWeekdayLong[d.weekday - 1]}, ${d.day} ${kMonthShort[d.month - 1]} '
    '${d.year}, ${formatClock(d)} ${timeZoneLabel(d)}';
