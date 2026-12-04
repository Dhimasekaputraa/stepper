/// Sumber waktu yang bisa diganti saat tes (NFR-MNT-03).
abstract class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// Format tanggal YYYY-MM-DD, dipakai untuk kolom log_date dan summary_date
/// Hari berganti pukul 00.00 (BR-07).
String toLogDate(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)}';
}