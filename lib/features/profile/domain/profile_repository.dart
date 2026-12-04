import 'profile.dart';

abstract class ProfileRepository {
  /// True bila baris user_profile ada. Dipakai router untuk menentukan
  /// apakah onboarding perlu ditampilkan (FR-PROF-01).
  Stream<bool> watchHasProfile();

  Stream<Profile?> watchProfile();

  /// Membuat user_profile, user_settings, reminder_settings, dan
  /// tracker_state dalam satu transaksi (FR-PROF-06). Kedua sakelar mati,
  /// interval 60 menit (BR-16).
  Future<void> createProfile(
    Profile profile, {
    required String activeStart, // HH:MM
    required String activeEnd, // HH:MM
    required DateTime now,
  });
}
