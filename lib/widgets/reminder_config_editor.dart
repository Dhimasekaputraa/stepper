import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../services/reminder/reminder_rules.dart';
import 'common.dart';

/// Input rentang waktu dan interval Pengingat Gerak. Dipakai di onboarding
/// dan Profile. Widget ini tidak menyimpan apa pun: nilai masuk lewat
/// parameter, perubahan keluar lewat [onChanged].
class ReminderConfigEditor extends StatelessWidget {
  const ReminderConfigEditor({
    super.key,
    required this.start,
    required this.end,
    required this.interval,
    required this.onChanged,
  });

  final String start; // HH:MM
  final String end; // HH:MM
  final int interval;
  final void Function({String? start, String? end, int? interval}) onChanged;

  Future<void> _pick(
    BuildContext context,
    String current,
    String help,
    ValueChanged<String> onPicked,
  ) async {
    final parts = current.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts.first) ?? 8,
        minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
      ),
      helpText: help,
    );
    if (picked != null) onPicked(hmFromParts(picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context) {
    final error = validateReminderConfig(
      start: start,
      end: end,
      intervalMinutes: interval,
    );
    final warning =
        error == null ? reminderSleepWarning(start: start, end: end) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Rentang waktu', style: AppText.body(13, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _TimeField(
                label: 'Mulai',
                value: start,
                onTap: () => _pick(
                  context,
                  start,
                  'Pengingat mulai aktif',
                  (v) => onChanged(start: v),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TimeField(
                label: 'Selesai',
                value: end,
                onTap: () => _pick(
                  context,
                  end,
                  'Pengingat berhenti aktif',
                  (v) => onChanged(end: v),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Ingatkan setiap', style: AppText.body(13, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in kReminderIntervals)
              ChoiceTile(
                selected: m == interval,
                selectedColor: context.colors.mintSoft,
                unselectedColor: context.colors.field,
                padding:
                    const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
                onTap: () => onChanged(interval: m),
                child: Text(
                  '$m menit',
                  style: AppText.body(
                    13,
                    weight: m == interval ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              error,
              style: AppText.body(
                12,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        if (warning != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(warning, style: AppText.body(12, color: context.colors.muted)),
          ),
        const SizedBox(height: 10),
        Text(
          'Pengingat hanya muncul bila kamu tidak bergerak selama waktu ini. '
          'Langkah tetap dihitung seharian.',
          style: AppText.body(11, color: context.colors.muted, height: 1.4),
        ),
      ],
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.field,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.body(11, color: context.colors.muted)),
              const SizedBox(height: 2),
              Text(
                formatHm(value),
                style: AppText.body(20, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}