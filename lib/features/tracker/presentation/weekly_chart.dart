import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../domain/week_summary.dart';

/// Grafik batang Senin-Minggu dengan garis target putus-putus.
/// Hari mendatang dan hari sebelum onboarding tidak diberi batang.
class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.days, required this.target});

  final List<WeekDay> days;
  final int target;

  static const _labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _chartHeight = 180.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final maxSteps = days.where((d) => d.counted).fold<int>(
          0,
          (m, d) => math.max(m, d.steps),
        );
    final maxY = math.max(math.max(maxSteps, target), 1) * 1.15;

    final description = StringBuffer('Grafik langkah minggu ini. ');
    for (var i = 0; i < days.length; i++) {
      if (days[i].counted) {
        description.write('${_labels[i]} ${formatThousands(days[i].steps)}. ');
      }
    }
    description.write('Target ${formatThousands(target)} langkah.');

    return Semantics(
      label: description.toString(),
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              height: _chartHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _TargetLinePainter(
                        y: _chartHeight * (1 - target / maxY),
                        color: scheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final d in days)
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                              width: 28,
                              height: !d.counted
                                  ? 0
                                  : math.max(
                                      _chartHeight * d.steps / maxY,
                                      d.steps > 0 ? 4 : 0,
                                    ),
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Container(height: 1.5, color: scheme.onSurface),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: Text(
                      _labels[i],
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        fontWeight: days[i].isToday
                            ? FontWeight.w800
                            : FontWeight.w400,
                      ),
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

class _TargetLinePainter extends CustomPainter {
  _TargetLinePainter({required this.y, required this.color});

  final double y;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    const dash = 5.0;
    const gap = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, size.width), y),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_TargetLinePainter old) =>
      old.y != y || old.color != color;
}
