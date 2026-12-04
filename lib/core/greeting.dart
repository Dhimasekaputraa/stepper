import '../data/models/user_profile.dart';
import 'calculations.dart';
import 'formatters.dart';

String buildGreeting(UserProfile profile, int todaySteps) {
  final name = escapeMarkdown(profile.nickname);
  if (todaySteps <= 0) {
    return 'Halo $name! Aku Stevi. Belum ada langkah tercatat hari ini. '
        'Mau mulai dari mana?';
  }
  final percent =
      (progressRatio(todaySteps, profile.dailyStepTarget) * 100).round();
  return 'Halo $name! Saya melihat kamu sudah mencapai '
      '**${formatInt(todaySteps)} langkah** hari ini '
      '($percent% dari targetmu). Mau mulai dari mana?';
}

String escapeMarkdown(String text) => text.replaceAllMapped(
      RegExp(r'[\\`*_\[\]()#~>]'),
      (m) => '\\${m[0]}',
    );