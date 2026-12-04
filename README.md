Stepper — Flutter + Gemini
Stepper adalah aplikasi mobile untuk membantu pengguna memantau kebiasaan berjalan kaki dan berkonsultasi dengan asisten aktivitas bernama Stevi.
Fitur yang sudah dibuat
- Onboarding profil pengguna: nama panggilan, jenis kelamin, usia, berat badan, dan tinggi badan.
- Penyimpanan profil secara lokal menggunakan shared_preferences. Profil tetap tersedia setelah aplikasi ditutup dan dibuka kembali.
- Beranda progres aktivitas dengan indikator langkah, target, jarak, kalori, grafik 7 hari, dan ringkasan.
- Halaman profil dan form edit informasi.
- Chat Stevi dengan konteks profil pengguna dan ringkasan aktivitas.
- Riwayat chat dipertahankan selama sesi aplikasi berjalan (belum disimpan sebagai riwayat permanen).
- Konfigurasi API key dan ID model Gemini melalui --dart-define.
Catatan penting tentang data aktivitas
Angka 8.621 langkah, target 10.000 langkah, jarak 6,8 km, 470 kkal, dan grafik mingguan adalah data contoh untuk mencocokkan rancangan UI. Proyek awal belum memiliki integrasi sensor langkah, Health Connect, Google Fit, atau perangkat wearable. Stevi juga diberi konteks bahwa angka tersebut merupakan data demo, bukan pembacaan sensor aktual.
Persiapan
1. Pasang Flutter SDK dan Android Studio.
2. Pastikan Android SDK, emulator atau perangkat Android tersedia.
3. Pastikan perintah flutter doctor tidak menunjukkan masalah pada toolchain Android.
4. Buat API key Gemini melalui Google AI Studio: https://aistudio.google.com/apikey
Menjalankan aplikasi
Ekstrak ZIP, buka terminal pada folder proyek stepper, lalu jalankan:
flutter pub get
flutter doctor
flutter devices
Jalankan aplikasi dengan API key Gemini:
flutter run --dart-define=GEMINI_API_KEY=API_KEY_ANDA
Model default yang dipakai adalah gemini-3.5-flash-lite. Untuk mengganti model tanpa mengubah source code:
flutter run --dart-define=GEMINI_API_KEY=API_KEY_ANDA --dart-define=GEMINI_MODEL=gemini-3.5-flash-lite
Jika API key belum diisi, onboarding, beranda, dan profil tetap dapat dibuka, tetapi saat pengguna mengirim chat, Stevi akan menampilkan pesan bahwa API key belum dikonfigurasi.

Untuk membuat APK Android:
flutter build apk --release --dart-define=GEMINI_API_KEY=API_KEY_ANDA
Hasil APK berada di build/app/outputs/flutter-apk/app-release.apk.
Menjalankan test
flutter test
Alur penggunaan
1. Pada pembukaan pertama, aplikasi menampilkan onboarding.
2. Isi nama panggilan, jenis kelamin, usia, berat badan, dan tinggi badan.
3. Tekan Lanjut. Profil akan disimpan di perangkat dan aplikasi berpindah ke halaman Home.
4. Gunakan navigasi bawah untuk membuka Home, AI Assistant, atau Profile.
5. Pada AI Assistant, ketik pertanyaan atau tekan chip rekomendasi. Pesan dikirim ke endpoint REST Gemini melalui package http dengan riwayat multi-turn yang dikelola oleh service aplikasi.
6. Pada Profile, tekan Edit Informasi untuk memperbarui data. Perubahan disimpan secara lokal.
Struktur source code utama
lib/
├── core/
│   └── app_theme.dart
├── data/
│   └── activity_data.dart
├── models/
│   └── user_profile.dart
├── screens/
│   ├── ai_assistant_screen.dart
│   ├── home_screen.dart
│   ├── main_shell.dart
│   ├── onboarding_screen.dart
│   └── profile_screen.dart
├── services/
│   ├── ai_instructor_service.dart
│   └── profile_storage_service.dart
├── widgets/
│   ├── greeting_header.dart
│   └── stepper_bottom_nav.dart
└── main.dart
Tentang ID model Gemini
Nama model yang disebut sebagai “Gemini 3.6 Flash Lite” tidak tercantum sebagai satu ID model pada daftar model Google yang saya periksa. Google mencantumkan gemini-3.6-flash dan gemini-3.5-flash-lite sebagai model yang berbeda. Karena permintaan menyebut varian Flash-Lite, source code menggunakan gemini-3.5-flash-lite sebagai default. ID model dapat diganti melalui GEMINI_MODEL apabila model yang Anda maksud memiliki ID lain dan tersedia untuk API key Anda.

Rujukan model: https://ai.google.dev/gemini-api/docs/models
Batasan arsitektur dan keamanan
- ZIP sumber yang diberikan hanya berisi aplikasi Flutter; tidak ada proyek Laravel atau backend API di dalam arsip.
- Karena itu, onboarding saat ini membuat profil lokal pada satu perangkat, bukan akun online dengan email/password, database pengguna, autentikasi, dan sinkronisasi multi-perangkat.
- Integrasi Gemini pada versi ini dilakukan langsung dari Flutter melalui REST API. SDK Dart google_generative_ai yang ada pada base code tidak dipakai lagi karena dokumentasi paketnya menyatakan SDK tersebut deprecated. API key yang dikirim melalui --dart-define tetap dapat diekstrak dari binary aplikasi. Cara ini hanya layak untuk prototipe/pengujian, bukan produksi.
- Untuk rilis publik, pindahkan pemanggilan Gemini ke backend (misalnya Laravel REST API), simpan API key di environment server, dan lindungi endpoint dengan autentikasi serta pembatasan request.
- Kuota gratis Gemini tidak berarti penggunaan tanpa batas. Batas penggunaan dan ketersediaan model bergantung pada akun, wilayah, model, serta kebijakan Google yang berlaku.