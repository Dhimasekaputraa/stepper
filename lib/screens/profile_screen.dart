import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../data/constants.dart';
import '../data/models/user_profile.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../services/reminder/notification_permission.dart';
import '../services/reminder/reminder_rules.dart';
import '../widgets/reminder_config_editor.dart';
import 'edit_bio_sheet.dart';
import '../widgets/floating_nav.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _name = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  double? _dragTarget;

  @override
  void initState() {
    super.initState();
    _name.text = context.read<AppState>().profile?.nickname ?? '';
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus) _commitName();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _commitName() async {
    final app = context.read<AppState>();
    final current = app.profile?.nickname ?? '';
    final text = _name.text.trim();
    if (text.isEmpty) {
      _name.text = current; // nama tidak boleh kosong
    } else if (text != current) {
      await app.updateProfile(nickname: text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final profile = app.profile;
    if (profile == null) return const SizedBox.shrink();

    final targetValue = _dragTarget ?? profile.dailyStepTarget.toDouble();
    final targetInt = targetValue.round();

    return Column(
      children: [
        const AppHeader(),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(24, 22, 24, 28 + floatingNavInset(context)),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Text('Profil Pengguna', style: AppText.display(34)),
              const SizedBox(height: 6),
              Text('Informasi Pembantu dalam melakukan perhitungan', style: AppText.body(13)),
              const SizedBox(height: 22),
              Text('Nama Panggilan', style: AppText.body(13)),
              const SizedBox(height: 8),
              TextField(
                controller: _name,
                focusNode: _nameFocus,
                maxLength: 20,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _nameFocus.unfocus(),
                style: AppText.body(16, weight: FontWeight.w700),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.field,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text('Informasi Fisik', style: AppText.display(26))),
                  InkWell(
                    onTap: () => showEditBioSheet(context),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        'Edit',
                        style: AppText.body(12, weight: FontWeight.w600, color: AppColors.primary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _InfoRow(
                icon: Icons.monitor_weight_outlined,
                label: 'Berat Badan',
                value: '${profile.weightKg.round()}',
                unit: ' kg',
              ),
              _InfoRow(
                icon: Icons.height,
                label: 'Tinggi Badan',
                value: '${profile.heightCm.round()}',
                unit: ' cm',
              ),
              _InfoRow(
                icon: Icons.calendar_month_outlined,
                label: 'Usia',
                value: '${profile.age}',
                unit: ' Tahun',
              ),
              _InfoRow(
                icon: profile.gender == Gender.male ? Icons.male : Icons.female,
                label: 'Jenis Kelamin',
                value: profile.gender.label,
                unit: '',
              ),
              const SizedBox(height: 18),
              Text('Pengaturan Aktivitas', style: AppText.display(26)),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.directions_run, color: AppColors.dark, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Target Harian', style: AppText.body(13, weight: FontWeight.w700)),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: formatInt(targetInt),
                          style: AppText.body(20, weight: FontWeight.w800, color: AppColors.primary),
                        ),
                        TextSpan(text: ' langkah', style: AppText.body(14)),
                      ],
                    ),
                  ),
                ],
              ),
              Slider(
                value: clampDouble(
                  targetValue,
                  Limits.stepTargetMin.toDouble(),
                  Limits.stepTargetMax.toDouble(),
                ),
                min: Limits.stepTargetMin.toDouble(),
                max: Limits.stepTargetMax.toDouble(),
                divisions: (Limits.stepTargetMax - Limits.stepTargetMin) ~/ 500,
                onChanged: (v) => setState(() => _dragTarget = v),
                onChangeEnd: (v) async {
                  await app.updateProfile(dailyStepTarget: v.round());
                  if (mounted) setState(() => _dragTarget = null);
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatInt(Limits.stepTargetMin), style: AppText.body(12, weight: FontWeight.w700, color: AppColors.muted)),
                  Text(formatInt(targetInt), style: AppText.body(18, weight: FontWeight.w800, color: AppColors.primary)),
                  Text(formatInt(Limits.stepTargetMax), style: AppText.body(12, weight: FontWeight.w700, color: AppColors.muted)),
                ],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () => _showPresets(context, app),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('Lebih lanjut >', style: AppText.body(12, weight: FontWeight.w600)),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _SettingRow(
                icon: Icons.local_fire_department,
                title: 'Target Kalori Harian',
                subtitle: '${profile.dailyCalorieTarget} kkal/hari',
                trailing: CounterPill(
                  valueText: '${profile.dailyCalorieTarget}',
                  pillWidth: 64,
                  onMinus: () => app.updateProfile(
                    dailyCalorieTarget: clampInt(
                      profile.dailyCalorieTarget - 10,
                      Limits.calorieMin,
                      Limits.calorieMax,
                    ),
                  ),
                  onPlus: () => app.updateProfile(
                    dailyCalorieTarget: clampInt(
                      profile.dailyCalorieTarget + 10,
                      Limits.calorieMin,
                      Limits.calorieMax,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const _ReminderSection(),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ Dialogs

  Future<void> _showPresets(BuildContext context, AppState app) {
    const presets = [
      (6000, 'Ringan'),
      (10000, 'Moderat'),
      (15000, 'Intensif'),
    ];
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pilih Target Cepat', style: AppText.body(16, weight: FontWeight.w800)),
              const SizedBox(height: 14),
              for (final preset in presets)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${formatInt(preset.$1)} langkah',
                    style: AppText.body(15, weight: FontWeight.w700),
                  ),
                  subtitle: Text(preset.$2, style: AppText.body(12)),
                  trailing: app.profile?.dailyStepTarget == preset.$1
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await app.updateProfile(dailyStepTarget: preset.$1);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          IconBadge(icon, size: 44),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.body(13)),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: value, style: AppText.body(21, weight: FontWeight.w800)),
                    if (unit.isNotEmpty)
                      TextSpan(text: unit, style: AppText.body(14, weight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBadge(icon, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.body(15, weight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppText.body(13)),
            ],
          ),
        ),
        trailing,
      ],
    );
  }
}

/// Bagian Pengingat Gerak: satu sakelar; bila menyala, muncul input rentang
/// waktu dan interval. Perubahan disimpan segera selama konfigurasinya valid.
class _ReminderSection extends StatefulWidget {
  const _ReminderSection();

  @override
  State<_ReminderSection> createState() => _ReminderSectionState();
}

class _ReminderSectionState extends State<_ReminderSection> {
  late String _start;
  late String _end;
  late int _interval;

  @override
  void initState() {
    super.initState();
    final r = context.read<AppState>().reminder;
    _start = r.activeStart;
    _end = r.activeEnd;
    _interval = r.idleIntervalMinutes;
  }

  Future<void> _toggle(bool on) async {
    final app = context.read<AppState>();
    if (on) {
      final granted = await ensureNotificationPermission(context);
      if (!granted || !mounted) return;
    }
    await app.saveReminder(
      app.reminder.copyWith(
        reminderEnabled: on,
        activeWindowEnabled: on,
        activeStart: _start,
        activeEnd: _end,
        idleIntervalMinutes: _interval,
      ),
    );
  }

  Future<void> _onConfigChanged({
    String? start,
    String? end,
    int? interval,
  }) async {
    setState(() {
      _start = start ?? _start;
      _end = end ?? _end;
      _interval = interval ?? _interval;
    });
    // Konfigurasi yang belum valid hanya ditampilkan galatnya, tidak disimpan.
    if (validateReminderConfig(
          start: _start,
          end: _end,
          intervalMinutes: _interval,
        ) !=
        null) {
      return;
    }
    final app = context.read<AppState>();
    await app.saveReminder(
      app.reminder.copyWith(
        activeStart: _start,
        activeEnd: _end,
        idleIntervalMinutes: _interval,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reminder = context.watch<AppState>().reminder;
    final on = reminder.reminderEnabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SettingRow(
          icon: Icons.notifications_active,
          title: 'Pengingat Gerak',
          subtitle: on
              ? '${formatHm(_start)} - ${formatHm(_end)} ${timeZoneLabel(DateTime.now())}, '
                  'setiap $_interval menit saat pasif'
              : 'Mati. Nyalakan agar diingatkan bergerak saat terlalu lama diam.',
          trailing: Switch(value: on, onChanged: _toggle),
        ),
        if (on) ...[
          const SizedBox(height: 16),
          ReminderConfigEditor(
            start: _start,
            end: _end,
            interval: _interval,
            onChanged: _onConfigChanged,
          ),
        ],
      ],
    );
  }
}
