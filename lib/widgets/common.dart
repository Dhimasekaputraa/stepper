import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/models/user_profile.dart';
import '../state/app_state.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final nickname = context.select<AppState, String>(
      (s) => s.profile?.nickname ?? 'Stepper',
    );
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.outline, width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Halo, $nickname!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(20, weight: FontWeight.w700),
                ),
              ),
              InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.read<AppState>().setTab(2),
                child: Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(
                    Icons.account_circle_outlined,
                    size: 38,
                    color: context.colors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol pil: hijau (utama) atau abu-abu (sekunder).
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.leadingIcon,
    this.secondary = false,
    this.expand = false,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final IconData? leadingIcon;
  final bool secondary;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: secondary ? context.colors.border : context.colors.primary,
          foregroundColor: secondary ? context.colors.ink : context.colors.onPrimary,
          disabledBackgroundColor: context.colors.border,
          disabledForegroundColor: context.colors.muted,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          shape: const StadiumBorder(),
          textStyle: AppText.body(15, weight: FontWeight.w700),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 18),
              const SizedBox(width: 8),
            ],
            Text(label),
            if (trailingIcon != null) ...[
              const SizedBox(width: 10),
              Icon(trailingIcon, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lingkaran mint berisi ikon (dipakai di Profil & onboarding).
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.colors.mintSoft,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 0.5, color: context.colors.accent),
    );
  }
}

/// Kartu putih berborder tipis.
class OutlineCard extends StatelessWidget {
  const OutlineCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.radius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? context.colors.border),
      ),
      child: child,
    );
  }
}


class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.selectedColor,
    this.unselectedColor,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final Color? selectedColor;
  final Color? unselectedColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(14);
    return Material(
      color: selected
          ? (selectedColor ?? context.colors.mint)
          : (unselectedColor ?? context.colors.chip),
      borderRadius: shape,
      child: InkWell(
        borderRadius: shape,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Pilihan Laki-laki / Perempuan.
class GenderPicker extends StatelessWidget {
  const GenderPicker({super.key, required this.value, required this.onChanged});

  final Gender value;
  final ValueChanged<Gender> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tile(Gender gender, IconData icon) {
      final selected = value == gender;
      return Expanded(
        child: ChoiceTile(
          selected: selected,
          onTap: () => onChanged(gender),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 34, color: context.colors.ink),
              const SizedBox(height: 4),
              Text(
                gender.label,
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
        tile(Gender.male, Icons.male),
        const SizedBox(width: 12),
        tile(Gender.female, Icons.female),
      ],
    );
  }
}

/// Tombol "-" [nilai] "+" dengan dukungan tahan-lama untuk mengulang.
class CounterPill extends StatelessWidget {
  const CounterPill({
    super.key,
    required this.valueText,
    required this.onMinus,
    required this.onPlus,
    this.pillWidth = 72,
  });

  final String valueText;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final double pillWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HoldButton(icon: Icons.remove, onTrigger: onMinus),
        const SizedBox(width: 6),
        Container(
          width: pillWidth,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.colors.mint,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            valueText,
            style: AppText.body(14, weight: FontWeight.w700, color: context.colors.dark),
          ),
        ),
        const SizedBox(width: 6),
        _HoldButton(icon: Icons.add, onTrigger: onPlus),
      ],
    );
  }
}

class _HoldButton extends StatefulWidget {
  const _HoldButton({required this.icon, required this.onTrigger});

  final IconData icon;
  final VoidCallback? onTrigger;

  @override
  State<_HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<_HoldButton> {
  Timer? _timer;

  void _startRepeating() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 90), (_) {
      widget.onTrigger?.call();
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTrigger != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTrigger,
      onLongPressStart: enabled ? (_) => _startRepeating() : null,
      onLongPressEnd: (_) => _stop(),
      onLongPressCancel: _stop,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: context.colors.mintSoft,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.transparent),
        ),
        child: Icon(
          widget.icon,
          size: 16,
          color: enabled ? context.colors.dark : context.colors.border,
        ),
      ),
    );
  }
}