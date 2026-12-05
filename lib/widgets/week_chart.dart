import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../data/models/day_steps.dart';


class WeekChart extends StatelessWidget {
  const WeekChart({
    super.key,
    required this.days,
    required this.average,
    this.target = 0,
  });

  final List<DaySteps> days;
  final int average;

  final int target;

  int get _ceiling {
    if (target > 0) return target;
    final fromDays = days.fold<int>(0, (m, d) => d.target > m ? d.target : m);
    return fromDays > 0 ? fromDays : 10000;
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    return Column(
      children: [
        SizedBox(
          height: 190,
          width: double.infinity,
          child: CustomPaint(
            painter: _BarsPainter(
              values: [for (final d in days) d.steps.toDouble()],
              average: average.toDouble(),
              ceiling: _ceiling.toDouble(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final d in days)
              Expanded(
                child: Center(
                  child: Text(
                    kWeekdayShort[d.date.weekday - 1],
                    style: AppText.body(
                      13,
                      weight: sameDay(d.date, today)
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: sameDay(d.date, today)
                          ? AppColors.primary
                          : AppColors.ink,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.values,
    required this.average,
    required this.ceiling,
  });

  final List<double> values;
  final double average;
  final double ceiling;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    var maxValue = ceiling;
    for (final v in values) {
      if (v > maxValue) maxValue = v;
    }
    if (average > maxValue) maxValue = average;
    if (maxValue <= 0) maxValue = 1;
    maxValue *= 1.08;

    final slot = size.width / values.length;
    final barWidth = slot * 0.62 > 36 ? 36.0 : slot * 0.62;
    final barPaint = Paint()..color = AppColors.primary;

    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      var h = values[i] / maxValue * size.height;
      if (h < 3) h = 3; // tetap terlihat walau langkahnya baru sedikit
      final left = i * slot + (slot - barWidth) / 2;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, size.height - h, barWidth, h),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        barPaint,
      );
    }

    // Garis dasar.
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()
        ..color = AppColors.ink.withValues(alpha: 0.35)
        ..strokeWidth = 1,
    );

    // Garis rata-rata (putus-putus), pada skala yang sama dengan batang.
    if (average > 0) {
      final y = size.height - average / maxValue * size.height;
      final dash = Paint()
        ..color = AppColors.ink
        ..strokeWidth = 1;
      var x = 0.0;
      while (x < size.width) {
        canvas.drawLine(Offset(x, y), Offset(x + 3, y), dash);
        x += 6;
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.average != average ||
      old.ceiling != ceiling ||
      old.values.toString() != values.toString();
}
