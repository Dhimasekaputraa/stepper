import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Pembungkus plugin notifikasi. Semua pemanggilan plugin ada di file ini.
///
/// CATATAN VERSI: kode ini memakai API parameter posisi (flutter_local_notifications
/// sampai 22.x). Mulai 23.0.0 parameter berubah menjadi bernama:
///   initialize(settings: ...)
///   show(id: ..., title: ..., body: ..., notificationDetails: ...)
/// Bila `flutter pub add` memasang versi 23+, sesuaikan dua pemanggilan itu.
class ReminderNotifier {
  ReminderNotifier([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const channelId = 'move_reminder';
  static const _channelName = 'Pengingat Gerak';
  static const _channelDescription =
      'Pengingat untuk bergerak bila kamu pasif terlalu lama.';

  /// Id tetap: notifikasi baru menggantikan yang lama (BR-23).
  static const _notificationId = 1001;

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      settings: const InitializationSettings(android: android),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            _channelName,
            description: _channelDescription,
            importance: Importance.high,
          ),
        );
  }

  Future<void> showMoveReminder(int idleMinutes) {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    return _plugin.show(
      id: _notificationId,
      title: 'Waktunya bergerak',
      body: 'Sudah $idleMinutes menit kamu belum bergerak. '
          'Yuk jalan sebentar atau lakukan peregangan!',
      notificationDetails: details,
    );
  }
}
