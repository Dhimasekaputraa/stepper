import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../data/constants.dart';
import '../data/models/user_profile.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../services/reminder/notification_permission.dart';
import '../services/reminder/reminder_rules.dart';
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
                  fillColor: context.colors.field,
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
                        style: AppText.body(12, weight: FontWeight.w600, color: context.colors.accent),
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
                  Icon(Icons.directions_run, color: context.colors.accent, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Target Harian', style: AppText.body(13, weight: FontWeight.w700)),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: formatInt(targetInt),
                          style: AppText.body(20, weight: FontWeight.w800, color: context.colors.accent),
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
                  Text(formatInt(Limits.stepTargetMin), style: AppText.body(12, weight: FontWeight.w700, color: context.colors.muted)),
                  Text(formatInt(targetInt), style: AppText.body(18, weight: FontWeight.w800, color: context.colors.accent)),
                  Text(formatInt(Limits.stepTargetMax), style: AppText.body(12, weight: FontWeight.w700, color: context.colors.muted)),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => _showPresets(context, app),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('Preset target', style: AppText.body(12, weight: FontWeight.w600, color: context.colors.accent)),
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
              const SizedBox(height: 26),
              Text('Tampilan', style: AppText.display(26)),
              const SizedBox(height: 14),
              const _ThemeModePicker(),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ Dialogs

  Future<void> _showPresets(BuildContext context, AppState app) {
    const presets = [
      (5000, 'Ringan'),
      (10000, 'Moderat'),
      (15000, 'Intensif'),
    ];
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colors.surface,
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
                  subtitle: Text(
                    preset.$2,
                    style: AppText.body(12, color: sheetContext.colors.ink),
                  ),
                  trailing: app.profile?.dailyStepTarget == preset.$1
                      ? Icon(Icons.check_circle, color: context.colors.accent)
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

/// Bagian Pengingat Gerak: satu sakelar; bila menyala, muncul tombol
/// "Edit waktu pengingat" yang membuka alur: jam mulai -> jam selesai -> jeda
/// (menit). Hasilnya disimpan setelah semua langkah dikonfirmasi.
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

  // ------------------------------------------------------- Alur edit jadwal

  static TimeOfDay _parseHm(String hm) {
    final parts = hm.split(RegExp(r'[:.]'));
    final h = int.tryParse(parts.first) ?? 0;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  Future<String?> _pickTime(String help, String current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseHm(current),
      helpText: help,
      confirmText: 'Lanjut',
      cancelText: 'Batal',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    return picked == null ? null : hmFromParts(picked.hour, picked.minute);
  }

  bool _isValid(String start, String end, int interval) {
    final error = validateReminderConfig(
      start: start,
      end: end,
      intervalMinutes: interval,
    );
    if (error == null) return true;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error.toString())));
    return false;
  }

  /// Jam mulai -> jam selesai -> jeda menit. Batal di langkah mana pun
  /// membatalkan seluruh perubahan.
  Future<void> _editSchedule() async {
    final start = await _pickTime('Waktu mulai', _start);
    if (start == null || !mounted) return;

    final end = await _pickTime('Waktu selesai', _end);
    if (end == null || !mounted) return;
    if (!_isValid(start, end, _interval)) return;

    final interval = await showDialog<int>(
      context: context,
      builder: (_) => _IntervalPickerDialog(initial: _interval),
    );
    if (interval == null || !mounted) return;
    if (!_isValid(start, end, interval)) return;

    await _onConfigChanged(start: start, end: end, interval: interval);
  }

  @override
  Widget build(BuildContext context) {
    final reminder = context.watch<AppState>().reminder;
    final on = reminder.reminderEnabled;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SettingRow(
          icon: Icons.notifications_active,
          title: 'Pengingat Gerak',
          subtitle: on
              ? '${formatHm(_start)} - ${formatHm(_end)} ${timeZoneLabel(DateTime.now())}, '
                  'setiap $_interval menit saat pasif'
              : 'Pengingat Nonaktif. Aktifkan untuk mendapat pengingat gerak',
          trailing: Switch(
            value: on,
            onChanged: _toggle,
            thumbColor: WidgetStateProperty.resolveWith((states) {
              if (!states.contains(WidgetState.selected)) return null;
              return isDark ? Colors.black : Colors.white;
            }),
            trackColor: WidgetStateProperty.resolveWith((states) {
              if (!states.contains(WidgetState.selected)) return null;
              return isDark ? context.colors.accent : context.colors.accent;
            }),
          ),
        ),
        if (on)
          Padding(
            // Sejajar dengan teks judul (lebar IconBadge 40 + jarak 12).
            padding: const EdgeInsets.only(left: 52, top: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Material(
                color: context.colors.mint,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: _editSchedule,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: context.colors.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Edit waktu pengingat',
                          style: AppText.body(
                            13,
                            weight: FontWeight.w700,
                            color: context.colors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Dialog melayang untuk memilih jeda pengingat (menit) dengan roda gulir.
/// Pilihannya preset; nilai tersimpan di luar daftar tetap ditampilkan.
class _IntervalPickerDialog extends StatefulWidget {
  const _IntervalPickerDialog({required this.initial});

  final int initial;

  @override
  State<_IntervalPickerDialog> createState() => _IntervalPickerDialogState();
}

class _IntervalPickerDialogState extends State<_IntervalPickerDialog> {
  static const double _itemExtent = 46;

  /// Satuan yang tampil di samping angka. Ubah ke 'm' bila ingin lebih ringkas.
  static const String _unit = 'menit';

  late final List<int> _items;
  late final FixedExtentScrollController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _items = {...kReminderIntervals, widget.initial}.toList()..sort();
    _index = _items.indexOf(widget.initial);
    _controller = FixedExtentScrollController(initialItem: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ingatkan setiap', style: AppText.body(16, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              'Geser untuk memilih jeda saat kamu tidak bergerak',
              style: AppText.body(12),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: _itemExtent * 3,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Pita sorotan untuk item yang terpilih.
                  Container(
                    height: _itemExtent,
                    decoration: BoxDecoration(
                      color: context.colors.field,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  ListWheelScrollView(
                    controller: _controller,
                    itemExtent: _itemExtent,
                    diameterRatio: 1.8,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (i) {
                      HapticFeedback.selectionClick();
                      setState(() => _index = i);
                    },
                    children: [
                      for (var i = 0; i < _items.length; i++)
                        Center(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${_items[i]}',
                                  style: i == _index
                                      ? AppText.body(22, weight: FontWeight.w800, color: context.colors.accent)
                                      : AppText.body(17, weight: FontWeight.w500, color: context.colors.muted),
                                ),
                                TextSpan(
                                  text: ' $_unit',
                                  style: AppText.body(
                                    14,
                                    weight: FontWeight.w600,
                                    color: i == _index ? context.colors.accent : context.colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Batal', style: AppText.body(14, weight: FontWeight.w600)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(_items[_index]),
                  child: Text(
                    'Simpan',
                    style: AppText.body(14, weight: FontWeight.w800, color: context.colors.accent),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Pilihan tema: Sistem / Terang / Gelap. Disimpan di AppState dan langsung
/// berlaku ke seluruh aplikasi.
class _ThemeModePicker extends StatelessWidget {
  const _ThemeModePicker();

  @override
  Widget build(BuildContext context) {
    final mode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    final app = context.read<AppState>();

    Widget tile(ThemeMode value, IconData icon, String label) {
      final selected = mode == value;
      return Expanded(
        child: ChoiceTile(
          selected: selected,
          onTap: () => app.setThemeMode(value),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 28, color: context.colors.ink),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppText.body(
                  13,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? context.colors.dark : context.colors.muted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(ThemeMode.system, Icons.brightness_auto_outlined, 'Sistem'),
        const SizedBox(width: 12),
        tile(ThemeMode.light, Icons.light_mode_outlined, 'Terang'),
        const SizedBox(width: 12),
        tile(ThemeMode.dark, Icons.dark_mode_outlined, 'Gelap'),
      ],
    );
  }
}