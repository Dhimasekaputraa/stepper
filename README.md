# Stepper

Aplikasi Mobile untuk memantau Aktivitas kegiatan berjalan kaki, dilengkapi **Stevi**, asisten aktivitas harianmu.

## Fitur

**Track Aktivitas Harianmu**
Mencatat langkah dari sensor langkah perangkat.
Data aktivitasmu disimpan sebagai Progres aktivitas harian, estimasi jarak dan kalori, serta Grafik mingguan.

**Profil dan target**
Sesuaikan profilmu melalui target langkah, target kalori, dan pengingat gerak.

**Pengingat Gerak**
Notifikasi dikirim saat pengguna pasif terlalu lama, dalam rentang jam yang dipilih.

**Asisten Stevi**
Chat dengan asisten virtual untuk membahas aktivitas harian.
Konteks diambil dari data kegiatan harian dan data profil pengguna.
Stevi dapat memberikan saran terkait aktivitas harianmu untuk menyesuaikan target harian melalui function calling.

## Teknologi

| Kebutuhan | Paket |
|---|---|
| State management | `provider` |
| Database lokal | `sqflite` |
| Preferensi tema | `shared_preferences` |
| Sensor langkah | `pedometer` |
| Notifikasi dan latar belakang | `flutter_local_notifications`, `workmanager` |
| Input suara | `speech_to_text` |
| Izin | `permission_handler` |
| AI | Gemini REST API melalui `http` |
| Tampilan | `google_fonts`, `flutter_markdown` |

## Persiapan

- Flutter SDK dengan Dart 3.13 atau lebih baru.
- Android Studio dan Android SDK (`compileSdk 37`).
- Perangkat Android fisik dengan sensor langkah (disarankan; emulator umumnya tidak menghasilkan langkah).
- API key Gemini dari [Google AI Studio](https://aistudio.google.com/apikey).

## Menjalankan Aplikasi

```bash
git clone https://github.com/dhimasekaputraa/stepper.git
cd stepper
flutter pub get
flutter run --dart-define=GEMINI_API_KEY=API_KEY_ANDA
```

Tanpa API key, fitur selain chat tetap dapat digunakan.


### Build APK

```bash
flutter build apk --release --dart-define=GEMINI_API_KEY=API_KEY_ANDA
```

Hasil: `build/app/outputs/flutter-apk/app-release.apk`

### Test

```bash
flutter test
```

## Izin Android

| Izin | Kegunaan |
|---|---|
| `ACTIVITY_RECOGNITION` | Membaca sensor langkah |
| `POST_NOTIFICATIONS` | Menampilkan pengingat gerak |
| `RECORD_AUDIO` | Input suara |
| `INTERNET` | Mengakses Gemini API |

## Struktur Proyek

```
lib/
├── core/        # konfigurasi, tema, perhitungan, format
├── data/        # database, model, repository
├── screens/     # onboarding, beranda, chat, profil
├── services/    # AI, input suara, pelacak langkah, pengingat
├── state/       # AppState dan ChatController
├── widgets/     # komponen UI
└── main.dart
test/            # unit test dan widget test
```

## Perhitungan

- Panjang langkah = tinggi badan × 0,415 (laki-laki) atau 0,413 (perempuan).
- Jarak = jumlah langkah × panjang langkah.
- Kalori = jarak (km) × berat badan (kg) × 0,9.

Jarak dan kalori adalah estimasi, bukan hasil pengukuran.

## Privasi

Profil, langkah, dan riwayat chat disimpan di perangkat. Saat memakai Stevi, pesan beserta konteks (nama panggilan, data fisik, target, dan data langkah) dikirim ke Google Gemini. Input suara memakai layanan pengenalan suara perangkat dan memerlukan internet.