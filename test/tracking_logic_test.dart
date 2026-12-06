import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/data/models/reminder_settings.dart';
import 'package:stepper/tracking/tracking_logic.dart';

void main() {
  group('computeStepDelta', () {
    test('pembacaan pertama menjadi titik awal (tanpa langkah)', () {
      final d = computeStepDelta(lastTotal: null, currentTotal: 5200);
      expect(d.isBaseline, isTrue);
      expect(d.steps, 0);
      expect(d.rebooted, isFalse);
    });

    test('total naik -> langkah baru adalah selisihnya', () {
      final d = computeStepDelta(lastTotal: 5200, currentTotal: 5350);
      expect(d.isBaseline, isFalse);
      expect(d.steps, 150);
      expect(d.rebooted, isFalse);
    });

    test('total sama -> 0 langkah, bukan restart', () {
      final d = computeStepDelta(lastTotal: 5200, currentTotal: 5200);
      expect(d.steps, 0);
      expect(d.rebooted, isFalse);
    });

    test('total turun -> ponsel restart, langkah baru = total sekarang', () {
      final d = computeStepDelta(lastTotal: 9000, currentTotal: 120);
      expect(d.rebooted, isTrue);
      expect(d.steps, 120);
      expect(d.isBaseline, isFalse);
    });

    test('baru restart dan belum melangkah -> 0 langkah', () {
      final d = computeStepDelta(lastTotal: 9000, currentTotal: 0);
      expect(d.rebooted, isTrue);
      expect(d.steps, 0);
    });
  });

  group('minutesOfDay', () {
    test('mengubah HH:MM menjadi menit', () {
      expect(minutesOfDay('00:00'), 0);
      expect(minutesOfDay('05:30'), 330);
      expect(minutesOfDay('18:30'), 1110);
    });
  });

  group('validateActiveWindow', () {
    test('rentang normal valid', () {
      expect(validateActiveWindow('05:00', '20:00'), isNull);
      expect(validateActiveWindow('16:00', '18:30'), isNull);
    });

    test('tepat 30 menit masih valid', () {
      expect(validateActiveWindow('08:00', '08:30'), isNull);
    });

    test('kurang dari 30 menit ditolak', () {
      expect(validateActiveWindow('08:00', '08:29'), contains('minimal'));
    });

    test('jam selesai tidak setelah jam mulai ditolak', () {
      expect(validateActiveWindow('20:00', '05:00'), contains('setelah'));
      expect(validateActiveWindow('08:00', '08:00'), contains('setelah'));
    });
  });

  group('isWithinActiveWindow', () {
    test('jam mulai termasuk, jam selesai tidak', () {
      expect(isWithinActiveWindow('06:00', '09:00', DateTime(2026, 12, 4, 6, 0)), isTrue);
      expect(isWithinActiveWindow('06:00', '09:00', DateTime(2026, 12, 4, 8, 59)), isTrue);
      expect(isWithinActiveWindow('06:00', '09:00', DateTime(2026, 12, 4, 9, 0)), isFalse);
      expect(isWithinActiveWindow('06:00', '09:00', DateTime(2026, 12, 4, 5, 59)), isFalse);
    });
  });

  group('shouldMonitor', () {
    final noon = DateTime(2026, 12, 4, 12, 0);

    test('sakelar mati -> tidak memantau walau di dalam rentang', () {
      const r = ReminderSettings(activeWindowEnabled: false);
      expect(shouldMonitor(r, noon), isFalse);
    });

    test('sakelar nyala dan di dalam rentang -> memantau', () {
      const r = ReminderSettings(
        activeWindowEnabled: true,
        activeStart: '05:00',
        activeEnd: '20:00',
      );
      expect(shouldMonitor(r, noon), isTrue);
    });

    test('sakelar nyala tetapi di luar rentang -> tidak memantau', () {
      const r = ReminderSettings(
        activeWindowEnabled: true,
        activeStart: '16:00',
        activeEnd: '18:30',
      );
      expect(shouldMonitor(r, noon), isFalse);
    });
  });
}
