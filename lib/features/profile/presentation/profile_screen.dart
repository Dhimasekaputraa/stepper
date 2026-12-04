import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/providers.dart';

/// Versi awal tab Profile: menampilkan data dan pintu ke layar debugging.
/// Edit profil, slider target, dan pengaturan pengingat menyusul.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text('Profil', style: text.headlineLarge),
            if (profile != null) ...[
              const SizedBox(height: 4),
              Text('Halo, ${profile.nickname}!', style: text.bodyLarge),
              const SizedBox(height: 24),
              _Section(
                title: 'Informasi fisik',
                rows: [
                  ('Berat badan', '${profile.weightKg.round()} kg'),
                  ('Tinggi badan', '${profile.heightCm.round()} cm'),
                  ('Usia', '${profile.age} tahun'),
                  ('Jenis kelamin', profile.gender.label),
                ],
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Pengaturan aktivitas',
                rows: [
                  (
                    'Target harian',
                    '${formatThousands(profile.dailyStepTarget)} langkah',
                  ),
                  ('Target kalori', '${profile.dailyCalorieTarget} kkal'),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Text('Debugging', style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Alat untuk pengembangan dan demo.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.sensors_rounded),
                    title: const Text('Diagnostik sensor'),
                    subtitle: const Text('Lihat pembacaan sensor langkah mentah'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/profile/diagnostic'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.chat_bubble_outline_rounded),
                    title: const Text('Uji chat Stevi'),
                    subtitle: const Text('Chatbot percobaan dengan data contoh'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/profile/chat-test'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.titleLarge),
            const SizedBox(height: 16),
            for (var i = 0; i < rows.length; i++) ...[
              Row(
                children: [
                  Expanded(child: Text(rows[i].$1, style: text.bodyMedium)),
                  Text(
                    rows[i].$2,
                    style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              if (i != rows.length - 1) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
