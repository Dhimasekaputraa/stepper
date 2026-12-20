import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../data/constants.dart';
import '../data/models/user_profile.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';


Future<void> showEditBioSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _EditBioSheet(),
  );
}

class _EditBioSheet extends StatefulWidget {
  const _EditBioSheet();

  @override
  State<_EditBioSheet> createState() => _EditBioSheetState();
}

class _EditBioSheetState extends State<_EditBioSheet> {
  late final TextEditingController _weight;
  late final TextEditingController _height;
  late final TextEditingController _age;
  late Gender _gender;

  String? _weightError;
  String? _heightError;
  String? _ageError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppState>().profile!;
    _weight = TextEditingController(text: p.weightKg.round().toString());
    _height = TextEditingController(text: p.heightCm.round().toString());
    _age = TextEditingController(text: p.age.toString());
    _gender = p.gender;
  }

  @override
  void dispose() {
    _weight.dispose();
    _height.dispose();
    _age.dispose();
    super.dispose();
  }

  String? _validate(String text, int min, int max, String unit) {
    final value = int.tryParse(text.trim());
    if (value == null) return 'Isi dengan angka';
    if (value < min || value > max) return 'Harus $min-$max $unit';
    return null;
  }

  Future<void> _save() async {
    final weightError = _validate(_weight.text, Limits.weightMin, Limits.weightMax, 'kg');
    final heightError = _validate(_height.text, Limits.heightMin, Limits.heightMax, 'cm');
    final ageError = _validate(_age.text, Limits.ageMin, Limits.ageMax, 'tahun');
    setState(() {
      _weightError = weightError;
      _heightError = heightError;
      _ageError = ageError;
    });
    if (weightError != null || heightError != null || ageError != null) return;

    final app = context.read<AppState>();
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    await app.updateProfile(
      weightKg: int.parse(_weight.text.trim()).toDouble(),
      heightCm: int.parse(_height.text.trim()).toDouble(),
      age: int.parse(_age.text.trim()),
      gender: _gender,
    );
    navigator.pop();
  }

  InputDecoration _decoration(String? error) => InputDecoration(
        errorText: error,
        filled: true,
        fillColor: context.colors.chip,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      );

  Widget _field(String label, TextEditingController controller, String? error) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body(14, weight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: AppText.body(15),
          decoration: _decoration(error),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        22,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Edit Informasi', style: AppText.body(16, weight: FontWeight.w800)),
                ),
                InkResponse(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _field('Berat Badan (kg)', _weight, _weightError)),
                const SizedBox(width: 12),
                Expanded(child: _field('Tinggi Badan (cm)', _height, _heightError)),
              ],
            ),
            const SizedBox(height: 14),
            _field('Usia', _age, _ageError),
            const SizedBox(height: 14),
            Text('Jenis Kelamin', style: AppText.body(14)),
            const SizedBox(height: 8),
            GenderPicker(
              value: _gender,
              onChanged: (g) => setState(() => _gender = g),
            ),
            const SizedBox(height: 20),
            PillButton(
              label: _saving ? 'Menyimpan...' : 'Simpan Perubahan',
              leadingIcon: Icons.save_outlined,
              expand: true,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}