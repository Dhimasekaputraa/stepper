import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/calculations.dart';
import '../core/formatters.dart';


class StepRing extends StatelessWidget {
  const StepRing({
    super.key,
    required this.steps,
    required this.target,
    this.foreground,
    this.trackColor,
    this.activeColor,
  });

  final int steps;
  final int target;

  /// Warna ikon dan teks di dalam cincin. Isi saat cincin diletakkan di atas
  /// kartu berwarna (mis. kartu hijau di Home); null = warna tema biasa.
  final Color? foreground;

  /// Warna trek dan busur. null = warna tema biasa.
  final Color? trackColor;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final ratio = progressRatio(steps, target);
    final percent = formatDecimal(ratio * 100, digits: 2);

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = clampDouble(constraints.maxWidth / 280, 0.7, 1.2);
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _RingPainter(
                  progress: clampDouble(ratio, 0, 1),
                  stroke: 26 * scale,
                  trackColor: trackColor ?? context.colors.primarySoft,
                  activeColor: activeColor ?? context.colors.accent,
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.directions_run_rounded,
                  size: 40 * scale,
                  color: foreground ?? context.colors.dark,
                ),
                Text(
                  formatInt(steps),
                  style: AppText.body(
                    56 * scale,
                    weight: FontWeight.w800,
                    color: foreground ?? context.colors.dark,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 6 * scale),
                Text(
                  'Target : ${formatInt(target)} langkah',
                  style: AppText.body(
                    14 * scale,
                    weight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
                SizedBox(height: 6 * scale),
                Text(
                  '$percent% Tercapai',
                  style: AppText.body(
                    14 * scale,
                    weight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.stroke,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final double stroke;
  final Color trackColor;
  final Color activeColor;

  // Mulai dari atas (jam 12) dan berputar penuh 360°
  static const double _startAngle = -math.pi / 2;
  static const double _sweepAngle = 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final rect = Rect.fromLTWH(
      (size.width - side) / 2 + stroke / 2,
      (size.height - side) / 2 + stroke / 2,
      side - stroke,
      side - stroke,
    );

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = trackColor;
    canvas.drawCircle(rect.center, rect.width / 2, track);

    if (progress > 0) {
      final active = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = activeColor;
      canvas.drawArc(rect, _startAngle, _sweepAngle * progress, false, active);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.stroke != stroke ||
      old.trackColor != trackColor ||
      old.activeColor != activeColor;
}