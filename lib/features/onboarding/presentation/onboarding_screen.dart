import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/providers.dart';
import '../../profile/domain/profile.dart';
import 'onboarding_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final TextEditingController _nickname;
  late final TextEditingController _age;

  @override
  void initState() {
    super.initState();
    final s = ref.read(onboardingControllerProvider);
    _nickname = TextEditingController(text: s.nickname);
    _age = TextEditingController(text: s.ageText);
  }

  @override
  void dispose() {
    _nickname.dispose();
    _age.dispose();
    super.dispose();
  }

  /// FR-PERM-01: jelaskan manfaat izin sebelum dialog sistem muncul.
  Future<void> _askActivityPermission() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Izinkan akses aktivitas fisik'),
        content: const Text(
          'Langkahkan Kakimu membaca sensor langkah di ponselmu untuk '
          'menghitung langkah harian. Tanpa izin ini, langkah tidak bisa '
          'dicatat.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Lanjut'),
          ),
        ],
      ),
    );
    await Permission.activityRecognition.request();
  }

  Future<void> _confirm() async {
    final controller = ref.read(onboardingControllerProvider.notifier);
    controller.setSaving(true);
    try {
      // Izin diminta setelah "Konfirmasi". Bila ditolak, profil tetap dibuat;
      // Home akan menampilkan petunjuk untuk mengaktifkannya nanti.
      await _askActivityPermission();
      if (!mounted) return;

      await ref.read(profileRepositoryProvider).createProfile(
            controller.buildProfile(),
            activeStart: ref.read(onboardingControllerProvider).window.start,
            activeEnd: ref.read(onboardingControllerProvider).window.end,
            now: ref.read(clockProvider).now(),
          );
      // Router otomatis pindah ke Home; perekam langkah mulai dari sana
      // dan pembacaan sensor pertama menjadi baseline (BR-08).
    } catch (e) {
      if (!mounted) return;
      controller.setSaving(false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil belum tersimpan. Coba tekan Konfirmasi lagi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: _ProgressSegments(step: state.step),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                children: [
                  Text(
                    state.step == 0 ? 'Profil pengguna' : 'Tentukan target',
                    style: text.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  if (state.step == 0)
                    ..._stepOne(state)
                  else
                    ..._stepTwo(state),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: _buildButtons(state),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtons(OnboardingState state) {
    final controller = ref.read(onboardingControllerProvider.notifier);

    if (state.step == 0) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: controller.next,
          child: const Text('Lanjut'),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: state.saving ? null : controller.back,
            child: const Text('Kembali'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: FilledButton(
            onPressed: state.saving ? null : _confirm,
            child: state.saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : const Text('Konfirmasi'),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------- langkah 1

  List<Widget> _stepOne(OnboardingState s) {
    final c = ref.read(onboardingControllerProvider.notifier);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return [
      TextField(
        controller: _nickname,
        maxLength: 30,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Nama panggilan',
          errorText: s.showErrors ? s.nicknameError : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onChanged: c.setNickname,
      ),
      const SizedBox(height: 12),
      Text('Jenis kelamin', style: text.titleMedium),
      const SizedBox(height: 8),
      Row(
        children: [
          for (final g in Gender.values) ...[
            Expanded(
              child: _ChoiceCard(
                title: g.label,
                selected: s.gender == g,
                onTap: () => c.setGender(g),
              ),
            ),
            if (g != Gender.values.last) const SizedBox(width: 12),
          ],
        ],
      ),
      if (s.showErrors && s.genderError != null)
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text(
            s.genderError!,
            style: text.bodySmall?.copyWith(color: scheme.error),
          ),
        ),
      const SizedBox(height: 20),
      TextField(
        controller: _age,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Usia (tahun)',
          errorText: s.showErrors ? s.ageError : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onChanged: c.setAge,
      ),
      const SizedBox(height: 20),
      _NumberStepper(
        label: 'Berat badan',
        value: '${s.weightKg}',
        unit: 'kg',
        onMinus: () => c.changeWeight(-1),
        onPlus: () => c.changeWeight(1),
      ),
      const SizedBox(height: 12),
      _NumberStepper(
        label: 'Tinggi badan',
        value: '${s.heightCm}',
        unit: 'cm',
        onMinus: () => c.changeHeight(-1),
        onPlus: () => c.changeHeight(1),
      ),
      const SizedBox(height: 20),
      Text(
        'Data disimpan di perangkatmu dan hanya dikirim ke Gemini setelah '
        'kamu menyetujuinya di fitur AI.',
        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
    ];
  }

  // ---------------------------------------------------------- langkah 2

  List<Widget> _stepTwo(OnboardingState s) {
    final c = ref.read(onboardingControllerProvider.notifier);
    final text = Theme.of(context).textTheme;

    return [
      Text('Target harian', style: text.titleMedium),
      const SizedBox(height: 8),
      for (final p in StepTargetPreset.values) ...[
        _ChoiceCard(
          title: p.label,
          subtitle: '${_thousands(p.steps)} langkah',
          selected: s.preset == p,
          onTap: () => c.setPreset(p),
        ),
        const SizedBox(height: 10),
      ],
      const SizedBox(height: 10),
      _NumberStepper(
        label: 'Target kalori harian',
        value: '${s.calorieTarget}',
        unit: 'kkal',
        onMinus: () => c.changeCalorie(-50),
        onPlus: () => c.changeCalorie(50),
      ),
      const SizedBox(height: 24),
      Text('Waktu aktivitas', style: text.titleMedium),
      const SizedBox(height: 4),
      Text(
        'Hanya mengisi jam awal. Pengingat tetap mati sampai kamu '
        'menyalakannya di Profil.',
        style: text.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      for (final w in ActiveWindowPreset.values) ...[
        _ChoiceCard(
          title: w.label,
          subtitle: w.display,
          selected: s.window == w,
          onTap: () => c.setWindow(w),
        ),
        const SizedBox(height: 10),
      ],
    ];
  }

  static String _thousands(int n) => n
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
}

// ------------------------------------------------------------- komponen

class _ProgressSegments extends StatelessWidget {
  const _ProgressSegments({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget segment(bool active) => Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 8,
            decoration: BoxDecoration(
              color: active ? scheme.primary : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );

    return Row(
      children: [
        segment(true),
        const SizedBox(width: 8),
        segment(step >= 1),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: selected ? scheme.onPrimary : scheme.onSurface,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: text.bodyMedium?.copyWith(
                          color: selected
                              ? scheme.onPrimary.withValues(alpha: 0.85)
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: scheme.primaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberStepper extends StatelessWidget {
  const _NumberStepper({
    required this.label,
    required this.value,
    required this.unit,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final String value;
  final String unit;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.bodyMedium),
                Text(
                  '$value $unit',
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: onMinus,
            icon: const Icon(Icons.remove_rounded),
            tooltip: 'Kurangi $label',
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            onPressed: onPlus,
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Tambah $label',
          ),
        ],
      ),
    );
  }
}
