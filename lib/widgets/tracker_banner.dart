import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../tracking/tracker_controller.dart';
import 'common.dart';


class TrackerBanner extends StatelessWidget {
  const TrackerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final tracker = context.watch<TrackerController>();
    if (!tracker.supported) return const SizedBox.shrink();

    String? message;
    String? actionLabel;
    switch (tracker.permission) {
      case TrackerPermission.unknown:
      case TrackerPermission.granted:
        if (tracker.sensorUnavailable) {
          message = 'Ponsel ini tidak punya sensor langkah, atau sensornya '
              'tidak bisa dibaca. Langkahmu tidak dapat dihitung.';
        }
      case TrackerPermission.denied:
        message = 'Izin aktivitas fisik belum diberikan. Tanpa izin ini, '
            'Stepper tidak bisa menghitung langkahmu.';
        actionLabel = 'Izinkan';
      case TrackerPermission.permanentlyDenied:
        message = 'Izin aktivitas fisik ditolak. Aktifkan di Pengaturan agar '
            'langkahmu terhitung.';
        actionLabel = 'Buka Pengaturan';
    }
    if (message == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: OutlineCard(
        color: AppColors.lime.withValues(alpha: 0.35),
        borderColor: AppColors.dark,
        radius: 18,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.directions_walk, color: AppColors.dark, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(message, style: AppText.body(12, height: 1.45)),
                ),
              ],
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: PillButton(
                  label: actionLabel,
                  height: 38,
                  onPressed: tracker.requestPermission,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<bool?> showActivityPermissionDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.background,
      title: Text('Izinkan akses aktivitas fisik', style: AppText.display(22)),
      content: Text(
        'Stepper membaca sensor langkah di ponselmu untuk menghitung langkah, '
        'jarak, dan kalori. Data langkah disimpan di perangkatmu.',
        style: AppText.body(13, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'Nanti',
            style: AppText.body(14, weight: FontWeight.w700, color: AppColors.muted),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'Lanjutkan',
            style: AppText.body(14, weight: FontWeight.w700, color: Colors.white),
          ),
        ),
      ],
    ),
  );
}
