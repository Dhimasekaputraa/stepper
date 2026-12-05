import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../data/constants.dart';
import '../data/models/reminder_settings.dart';
import '../data/models/user_profile.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../services/tracker/activity_permission.dart';


class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _step = 0;
  bool _saving = false;

  // Tahap 1
  final TextEditingController _nameController = TextEditingController();
  Gender _gender = Gender.male;
  int _age = 20;
  int _weight = 70;
  int _height = 170;

  // Tahap 2
  int _stepTarget = 10000;
  int _calorieTarget = 550;
  ActivityWindow _window = ActivityWindow.flexible;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _nameValid => _nameController.text.trim().isNotEmpty;

  Future<void> _confirm() async {
    final app = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await requestActivityPermission(context);
      if(!mounted) return;
      await app.createProfile(
        nickname: _nameController.text,
        age: _age,
        gender: _gender,
        heightCm: _height,
        weightKg: _weight,
        stepTarget: _stepTarget,
        calorieTarget: _calorieTarget,
        window: _window,
      );
      // Setelah sukses, root otomatis berpindah ke Beranda.
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan profil. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = 0);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: _ProgressHeader(step: _step),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: _step == 0 ? _buildProfileStep() : _buildTargetStep(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: _step == 0 ? _buildNextBar() : _buildConfirmBar(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Perkenalkan Dirimu', style: AppText.display(36)),
        const SizedBox(height: 10),
        Text(
          'Bantu Stevi menghitung kalori, rentang detak gerak, dan target '
          'langkah harianmu secara akurat.',
          style: AppText.body(14, height: 1.4),
        ),
        const SizedBox(height: 24),
        OutlineCard(
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nama Panggilan', style: AppText.body(16, weight: FontWeight.w600)),
              const SizedBox(height: 10),
              TextField(
                controller: _nameController,
                maxLength: 20,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                style: AppText.body(17, weight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'Nama panggilanmu',
                  hintStyle: AppText.body(16, color: AppColors.muted),
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.field,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlineCard(
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Jenis Kelamin', style: AppText.body(16, weight: FontWeight.w600)),
              const SizedBox(height: 10),
              GenderPicker(
                value: _gender,
                onChanged: (g) => setState(() => _gender = g),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlineCard(
          radius: 22,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Usia', style: AppText.body(16, weight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(
                      '$_age Tahun',
                      style: AppText.body(24, weight: FontWeight.w800, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  _ArrowButton(
                    icon: Icons.arrow_drop_up_rounded,
                    onTap: () => setState(
                      () => _age = clampInt(_age + 1, Limits.ageMin, Limits.ageMax),
                    ),
                  ),
                  _ArrowButton(
                    icon: Icons.arrow_drop_down_rounded,
                    onTap: () => setState(
                      () => _age = clampInt(_age - 1, Limits.ageMin, Limits.ageMax),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Berat Badan (kg)',
                value: _weight,
                unit: 'kg',
                min: Limits.weightMin,
                max: Limits.weightMax,
                onChanged: (v) => setState(() => _weight = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                label: 'Tinggi Badan (cm)',
                value: _height,
                unit: 'cm',
                min: Limits.heightMin,
                max: Limits.heightMax,
                onChanged: (v) => setState(() => _height = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.lock, size: 16, color: AppColors.muted),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Data ini hanya digunakan untuk kalibrasi algoritma langkah dan '
                'perhitungan kalori harianmu. Stepper menjunjung privasi lokal '
                'di perangkatmu.',
                style: AppText.body(11, color: AppColors.muted, height: 1.5),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNextBar() {
    return Align(
      alignment: Alignment.centerRight,
      child: PillButton(
        label: 'Lanjut',
        trailingIcon: Icons.arrow_forward,
        onPressed: _nameValid
            ? () {
                FocusScope.of(context).unfocus();
                setState(() => _step = 1);
              }
            : null,
      ),
    );
  }


  Widget _buildTargetStep() {
    const options = [
      _TargetOption(6000, 'Ringan', Icons.accessibility_new),
      _TargetOption(10000, 'Moderat', Icons.directions_walk),
      _TargetOption(15000, 'Intensif', Icons.directions_run),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tentukan Target', style: AppText.display(36)),
        const SizedBox(height: 10),
        Text(
          'Pilih target yang sesuai denganmu. Stevi akan menyesuaikan '
          'rekomendasi harian berdasarkan ritme ini.',
          style: AppText.body(14, height: 1.4),
        ),
        const SizedBox(height: 24),
        OutlineCard(
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconBadge(Icons.directions_run, size: 36),
                  const SizedBox(width: 10),
                  Text('Target Harian', style: AppText.body(17, weight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < options.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        children: [
                          ChoiceTile(
                            selected: _stepTarget == options[i].steps,
                            selectedColor: AppColors.mintSoft,
                            unselectedColor: AppColors.field,
                            onTap: () =>
                                setState(() => _stepTarget = options[i].steps),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: SizedBox(
                              width: double.infinity,
                              child: Column(
                                children: [
                                  Icon(options[i].icon, size: 26),
                                  const SizedBox(height: 6),
                                  Text(
                                    formatInt(options[i].steps),
                                    style: AppText.body(20, weight: FontWeight.w800),
                                  ),
                                  Text(
                                    'Langkah',
                                    style: AppText.body(11, weight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            options[i].label,
                            style: AppText.body(
                              14,
                              weight: _stepTarget == options[i].steps
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlineCard(
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconBadge(Icons.local_fire_department, size: 36),
                  const SizedBox(width: 10),
                  Text('Target Kalori Harian', style: AppText.body(17, weight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$_calorieTarget',
                            style: AppText.body(30, weight: FontWeight.w800),
                          ),
                          TextSpan(
                            text: ' kkal/hari',
                            style: AppText.body(16, weight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                  CounterPill(
                    valueText: '$_calorieTarget',
                    pillWidth: 64,
                    onMinus: () => setState(
                      () => _calorieTarget = clampInt(
                        _calorieTarget - 10,
                        Limits.calorieMin,
                        Limits.calorieMax,
                      ),
                    ),
                    onPlus: () => setState(
                      () => _calorieTarget = clampInt(
                        _calorieTarget + 10,
                        Limits.calorieMin,
                        Limits.calorieMax,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlineCard(
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconBadge(Icons.schedule, size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Waktu Aktivitas', style: AppText.body(17, weight: FontWeight.w700)),
                  ),
                  Text(
                    'Bisa diubah nanti',
                    style: AppText.body(10, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final window in ActivityWindow.values) ...[
                    if (window != ActivityWindow.values.first)
                      const SizedBox(width: 10),
                    Expanded(
                      child: ChoiceTile(
                        selected: _window == window,
                        selectedColor: AppColors.mintSoft,
                        unselectedColor: AppColors.field,
                        onTap: () => setState(() => _window = window),
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 6,
                        ),
                        child: Column(
                          children: [
                            Icon(_windowIcon(window), size: 28),
                            const SizedBox(height: 8),
                            Text(
                              window.title,
                              textAlign: TextAlign.center,
                              style: AppText.body(13, weight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              window.subtitle,
                              textAlign: TextAlign.center,
                              style: AppText.body(10, weight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _windowIcon(ActivityWindow window) {
    switch (window) {
      case ActivityWindow.morning:
        return Icons.wb_sunny_outlined;
      case ActivityWindow.evening:
        return Icons.wb_twilight;
      case ActivityWindow.flexible:
        return Icons.all_inclusive;
    }
  }

  Widget _buildConfirmBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        PillButton(
          label: 'Kembali',
          secondary: true,
          onPressed: _saving ? null : () => setState(() => _step = 0),
        ),
        const SizedBox(width: 12),
        PillButton(
          label: _saving ? 'Menyimpan...' : 'Konfirmasi',
          onPressed: _saving ? null : _confirm,
        ),
      ],
    );
  }
}

class _TargetOption {
  const _TargetOption(this.steps, this.label, this.icon);

  final int steps;
  final String label;
  final IconData icon;
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    Widget bar(bool active) => Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            bar(true),
            const SizedBox(width: 12),
            bar(step >= 1),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          step == 0 ? 'Profil Pengguna' : 'Target Harian',
          style: AppText.body(12, weight: FontWeight.w600, color: AppColors.primary),
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 22,
      child: Icon(icon, size: 30, color: AppColors.muted),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final String unit;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const valueColor = Color(0xFF444444);
    return OutlineCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.body(13, weight: FontWeight.w600)),
          const SizedBox(height: 14),
          Center(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$value',
                    style: AppText.body(38, weight: FontWeight.w800, color: valueColor),
                  ),
                  TextSpan(
                    text: ' $unit',
                    style: AppText.body(22, weight: FontWeight.w700, color: valueColor),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: CounterPill(
              valueText: '$value',
              pillWidth: 48,
              onMinus: () => onChanged(clampInt(value - 1, min, max)),
              onPlus: () => onChanged(clampInt(value + 1, min, max)),
            ),
          ),
        ],
      ),
    );
  }
}
