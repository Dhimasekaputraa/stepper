import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/providers.dart';
import '../../profile/domain/profile.dart';
import '../domain/estimates.dart';
import '../domain/home_summary.dart';
import '../domain/week_summary.dart';
import 'weekly_chart.dart';

/// Home: header, progres langkah, jarak/kalori, grafik minggu ini, ringkasan.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final steps = ref.watch(todayStepsProvider).value ?? 0;
    final week = ref.watch(weekSummaryProvider).value;

    return Scaffold(
      body: SafeArea(
        child: profile == null
            ? const Center(child: CircularProgressIndicator())
            : _HomeBody(profile: profile, steps: steps, week: week),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.profile,
    required this.steps,
    required this.week,
  });

  final Profile profile;
  final int steps;
  final WeekSummary? week;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final km = distanceKm(
      steps: steps,
      heightCm: profile.heightCm,
      gender: profile.gender,
    );
    final kcal = caloriesKcal(
      steps: steps,
      heightCm: profile.heightCm,
      weightKg: profile.weightKg,
      gender: profile.gender,
    );
    final weeklyAvg = week?.avgPerDay ?? 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Halo, ${profile.nickname}!',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              tooltip: 'Profil',
              iconSize: 32,
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => context.go('/profile'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Progres aktivitas', style: text.headlineLarge),
        Text(
          'Pantau aktivitas harianmu',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        _StepsCard(steps: steps, target: profile.dailyStepTarget),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Jarak (perkiraan)',
                value: formatKm(km),
                unit: 'km',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                label: 'Kalori (perkiraan)',
                value: '$kcal',
                unit: 'kkal',
              ),
            ),
          ],
        ),
        if (week != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Aktivitas 7 hari terakhir', style: text.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Rata-rata ${formatThousands(weeklyAvg)} langkah/hari',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  WeeklyChart(
                    days: week!.days,
                    target: profile.dailyStepTarget,
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Card(
          color: scheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ringkasan', style: text.titleLarge),
                const SizedBox(height: 8),
                Text(
                  buildHomeSummary(
                    steps: steps,
                    km: km,
                    kcal: kcal,
                    weeklyAverage: weeklyAvg,
                  ),
                  style: text.bodyMedium?.copyWith(height: 1.45),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () => context.go('/ai'),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    iconAlignment: IconAlignment.end,
                    label: const Text('Konsultasi sekarang'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.steps, required this.target});

  final int steps;
  final int target;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final progress = (steps / target).clamp(0.0, 1.0);
    final percent = (steps * 100 / target).floor();
    final remaining = target - steps;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, __) => CircularProgressIndicator(
                      value: value,
                      strokeWidth: 18,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.onPrimary.withValues(alpha: 0.15),
                      color: scheme.primaryContainer,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatThousands(steps),
                      style: text.displayMedium?.copyWith(
                        color: scheme.onPrimary,
                        fontSize: 52,
                      ),
                    ),
                    Text(
                      'Target ${formatThousands(target)}',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '$percent% tercapai',
            style: text.titleMedium?.copyWith(
              color: scheme.primaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            remaining > 0
                ? '${formatThousands(remaining)} langkah lagi untuk mencapai target'
                : 'Target hari ini tercapai!',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onPrimary),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.bodyMedium),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value, style: text.headlineMedium),
                const SizedBox(width: 6),
                Text(unit, style: text.bodyMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
