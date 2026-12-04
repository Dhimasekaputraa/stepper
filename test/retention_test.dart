import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/core/retention.dart';

void main() {
  group('retentionCutoffKey', () {
    test('90 hari = hari ini + 89 hari sebelumnya', () {
      expect(retentionCutoffKey(DateTime(2026, 12, 4), 90), '2026-09-06');
    });

    test('jam pada hari yang sama tidak memengaruhi batas', () {
      expect(
        retentionCutoffKey(DateTime(2026, 12, 4, 23, 59), 90),
        retentionCutoffKey(DateTime(2026, 12, 4, 0, 1), 90),
      );
    });

    test('melewati pergantian bulan dan tahun', () {
      expect(retentionCutoffKey(DateTime(2026, 3, 1), 2), '2026-02-28');
      expect(retentionCutoffKey(DateTime(2027, 1, 2), 5), '2026-12-29');
    });

    test('1 hari = hanya hari ini', () {
      expect(retentionCutoffKey(DateTime(2026, 12, 4), 1), '2026-12-04');
    });
  });

  test('retensi step_logs sesuai spesifikasi (90 hari)', () {
    expect(kStepLogRetentionDays, 90);
  });
}