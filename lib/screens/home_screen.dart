import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/calculations.dart';
import '../core/formatters.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/step_ring.dart';
import '../widgets/week_chart.dart';
import '../widgets/floating_nav.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _onReminderBellTap(BuildContext context, AppState app) async {
    final willEnable = !app.reminder.reminderEnabled;
    await app.toggleReminder(context);
    if (!context.mounted) return;

    final isEnabledNow = app.reminder.reminderEnabled;
    if (willEnable && !isEnabledNow) return;

    final duration = isEnabledNow
        ? const Duration(seconds: 4)
        : const Duration(seconds: 2);

    final message = isEnabledNow
        ? 'Pengingat gerak aktif. Atur di halaman profil.'
        : 'Pengingat gerak dinonaktifkan.';

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();

    final controller = messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          floatingNavInset(context) - 12,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: context.colors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        duration: duration,
        content: Text(
          message,
          style: AppText.body(
            12,
            weight: FontWeight.w600,
            color: context.colors.onPrimary,
          ),
        ),
        action: isEnabledNow
            ? SnackBarAction(
                label: 'Profil',
                textColor: context.colors.onPrimary,
                onPressed: () {
                  messenger.hideCurrentSnackBar();
                  app.setTab(2);
                },
              )
            : null,
      ),
    );

    Future<void>.delayed(duration, () {
      if (context.mounted) {
        try {
          controller.close();
        } catch (_) {}
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final profile = app.profile;
    if (profile == null) return const SizedBox.shrink();

    final steps = app.todaySteps;
    final target = profile.dailyStepTarget;
    final km = distanceKm(steps, profile.heightCm, profile.gender);
    final kcal =
        estimateCalories(steps, profile.heightCm, profile.weightKg, profile.gender);
    final remaining = target - steps;
    final reminderEnabled = app.reminder.reminderEnabled;

    return Column(
      children: [
        const AppHeader(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: app.refreshSteps,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + floatingNavInset(context)),
              children: [
                Text('Progres Aktivitas', style: AppText.display(34)),
                const SizedBox(height: 4),
                Text('Pantau Aktivitas Harianmu', style: AppText.body(13)),
                const SizedBox(height: 18),
                _StepsCard(
                  steps: steps,
                  target: target,
                  remaining: remaining,
                  reminderEnabled: reminderEnabled,
                  onBellTap: () => _onReminderBellTap(context, app),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        title: 'Jarak',
                        value: formatDecimal(km),
                        unit: 'km',
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _MetricTile(
                        title: 'Kalori',
                        value: formatInt(kcal),
                        unit: 'kkal',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _WeekCard(app: app),
                const SizedBox(height: 16),
                _SummaryCard(
                  steps: steps,
                  km: km,
                  kcal: kcal,
                  weekAverage: app.weekAverage,
                  onConsult: () => app.setTab(1),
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
  const _StepsCard({
    required this.steps,
    required this.target,
    required this.remaining,
    required this.reminderEnabled,
    required this.onBellTap,
  });

  final int steps;
  final int target;
  final int remaining;
  final bool reminderEnabled;
  final VoidCallback onBellTap;

  @override
  Widget build(BuildContext context) {
    return OutlineCard(
      color: context.colors.primary,
      borderColor: context.colors.outline,
      radius: 24,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Langkah',
                  style: AppText.body(16, weight: FontWeight.w700, color: context.colors.onPrimary),
                ),
              ),
              InkResponse(
                onTap: onBellTap,
                child: Icon(
                  reminderEnabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_rounded,
                  color: reminderEnabled
                      ? context.colors.onPrimary
                      : context.colors.onPrimary.withValues(alpha: 0.45),
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: AspectRatio(
              aspectRatio: 1,
              child: StepRing(
                steps: steps,
                target: target,
                foreground: context.colors.onPrimary,
                trackColor: context.colors.onPrimary.withValues(alpha: 0.35),
                activeColor: context.colors.onPrimary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: context.colors.onPrimary),
            ),
            child: Text(
              remaining > 0
                  ? '${formatInt(remaining)} Langkah Lagi untuk mencapai Target'
                  : 'Target hari ini tercapai!',
              textAlign: TextAlign.center,
              style: AppText.body(12, weight: FontWeight.w700, color: context.colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.value,
    required this.unit,
  });

  final String title;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return OutlineCard(
      color: context.colors.surfaceTint,
      borderColor: context.colors.outline,
      radius: 22,
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.body(16, weight: FontWeight.w700, color: context.colors.dark),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: AppText.body(44, weight: FontWeight.w800, color: context.colors.accent),
                  ),
                  TextSpan(
                    text: ' $unit',
                    style: AppText.body(18, weight: FontWeight.w600, color: context.colors.accent),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    return OutlineCard(
      color: context.colors.surfaceTint,
      borderColor: context.colors.outline,
      radius: 22,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aktivitas 7 Hari Terakhir',
            style: AppText.body(20, weight: FontWeight.w800, color: context.colors.dark),
          ),
          const SizedBox(height: 6),
          Text(
            'Rata - rata ${formatInt(app.weekAverage)} Langkah/Hari',
            style: AppText.body(13),
          ),
          const SizedBox(height: 22),
          WeekChart(days: app.week, average: app.weekAverage),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.steps,
    required this.km,
    required this.kcal,
    required this.weekAverage,
    required this.onConsult,
  });

  final int steps;
  final double km;
  final int kcal;
  final int weekAverage;
  final VoidCallback onConsult;

  @override
  Widget build(BuildContext context) {
    return OutlineCard(
      color: context.colors.mintSoft,
      borderColor: context.colors.outline,
      radius: 22,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan',
            style: AppText.body(17, weight: FontWeight.w800, color: context.colors.dark),
          ),
          const SizedBox(height: 8),
          Text(
            'Hari ini kamu mencapai ${formatInt(steps)} langkah dengan jarak '
            '${formatDecimal(km)} km dan membakar sekitar $kcal kkal. '
            'Rata-rata langkah minggu ini adalah ${formatInt(weekAverage)}. '
            'Konsultasikan kepada Stevi untuk mendapatkan rekomendasi.',
            style: AppText.body(12, height: 1.5),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: PillButton(
              label: 'Konsultasi Sekarang',
              trailingIcon: Icons.arrow_forward,
              height: 40,
              onPressed: onConsult,
            ),
          ),
        ],
      ),
    );
  }
}