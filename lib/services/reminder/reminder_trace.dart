import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

// Jejak diagnostik pengecekan pengingat, ditulis ke berkas teks di folder
// database aplikasi. Berguna karena pengecekan berjalan saat aplikasi
// ditutup, sehingga tidak ada layar yang bisa menampilkannya.
//
// Baca dari komputer (build debug):
//   adb shell run-as com.example.stepper cat databases/reminder_check.log
class ReminderTrace {
  const ReminderTrace._();

  static const _fileName = 'reminder_check.log';
  static const _maxBytes = 100 * 1024;

  static Future<void> write(String line) async {
    try {
      final dir = await getDatabasesPath();
      final file = File(p.join(dir, _fileName));
      if (await file.exists() && await file.length() > _maxBytes) {
        await file.delete();
      }
      await file.writeAsString(
        '${DateTime.now().toIso8601String()} $line\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (_) {
      // Diagnostik tidak boleh mengganggu pengecekan.
    }
  }
}
