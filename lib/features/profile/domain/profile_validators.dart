/// Batas validasi dari BR-01.
class ProfileLimits {
  ProfileLimits._();

  static const nicknameMax = 30;
  static const ageMin = 10;
  static const ageMax = 100;
  static const heightMin = 100;
  static const heightMax = 250;
  static const weightMin = 20;
  static const weightMax = 300;
}

String? validateNickname(String value) {
  final v = value.trim();
  if (v.isEmpty) return 'Nama panggilan wajib diisi';
  if (v.length > ProfileLimits.nicknameMax) {
    return 'Maksimal ${ProfileLimits.nicknameMax} karakter';
  }
  return null;
}

String? validateAge(String value) {
  final n = int.tryParse(value.trim());
  if (n == null) return 'Usia wajib diisi dengan angka bulat';
  if (n < ProfileLimits.ageMin || n > ProfileLimits.ageMax) {
    return 'Usia harus ${ProfileLimits.ageMin}–${ProfileLimits.ageMax} tahun';
  }
  return null;
}
