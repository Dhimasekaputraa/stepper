import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/core/greeting.dart';
import 'package:stepper/data/models/user_profile.dart';

UserProfile _profile(String name) => UserProfile(
      nickname: name,
      age: 20,
      gender: Gender.male,
      heightCm: 180,
      weightKg: 70,
      dailyStepTarget: 10000,
      dailyCalorieTarget: 550,
      createdAt: 0,
      updatedAt: 0,
    );

void main() {
  group('buildGreeting', () {
    test('tanpa langkah memakai nama pengguna', () {
      expect(
        buildGreeting(_profile('Stepper'), 0),
        'Halo Stepper! Aku Stevi. Belum ada langkah tercatat hari ini. '
        'Mau mulai dari mana?',
      );
    });

    test('nama baru langsung tampil pada sapaan berikutnya', () {
      expect(buildGreeting(_profile('Rina'), 0), startsWith('Halo Rina!'));
      expect(buildGreeting(_profile('Budi'), 0), startsWith('Halo Budi!'));
    });

    test('dengan langkah menampilkan jumlah dan persentase', () {
      final text = buildGreeting(_profile('Rina'), 8621);
      expect(text, contains('Halo Rina!'));
      expect(text, contains('**8.621 langkah**'));
      expect(text, contains('(86% dari targetmu)'));
    });

    test('karakter Markdown pada nama di-escape', () {
      expect(escapeMarkdown('a_b*c'), r'a\_b\*c');
      expect(buildGreeting(_profile('Rina_'), 0), startsWith(r'Halo Rina\_!'));
    });
  });
}