import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Memastikan izin notifikasi ada. Dipanggil saat sakelar Pengingat Gerak
/// dinyalakan (BR-24). Bila ditolak, tampilkan pesan dengan tombol ke setelan
/// dan kembalikan false (sakelar tetap mati).
Future<bool> ensureNotificationPermission(BuildContext context) async {
  var status = await Permission.notification.status;
  if (status.isGranted) return true;

  status = await Permission.notification.request();
  if (status.isGranted) return true;

  if (!context.mounted) return false;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: const Text(
        'Izin notifikasi ditolak. Aktifkan di setelan agar pengingat bisa muncul.',
      ),
      action: SnackBarAction(label: 'Buka setelan', onPressed: openAppSettings),
    ),
  );
  return false;
}
