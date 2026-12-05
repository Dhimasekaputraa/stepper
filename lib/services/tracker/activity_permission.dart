import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Menjelaskan manfaat izin aktivitas fisik, lalu menampilkan dialog sistem
/// (FR-PERM-01). Bila ditolak, aplikasi tetap lanjut; langkah baru mulai
/// terhitung setelah izin diberikan.
Future<PermissionStatus> requestActivityPermission(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: const Text('Izinkan akses aktivitas fisik'),
      content: const Text(
        'Stepper membaca sensor langkah di ponselmu untuk menghitung langkah '
        'harian. Tanpa izin ini, langkah tidak bisa dicatat.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Lanjut'),
        ),
      ],
    ),
  );
  return Permission.activityRecognition.request();
}
