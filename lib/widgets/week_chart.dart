import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../data/models/day_steps.dart';

/// Grafik batang langkah mingguan. Ketuk satu hari untuk menampilkan jumlah
/// langkahnya; ketuk lagi (atau hari lain) untuk menyembunyikan/berpindah.
class WeekChart extends StatefulWidget {
  const WeekChart({
    super.key,
    required this.days,
    required this.average,
    this.target = 0,
  });

  final List<DaySteps> days;
  final int average;

  final int target;

  @override
  State<WeekChart> createState() => _WeekChartState();
}

class _WeekChartState extends State<WeekChart> {
  /// Indeks hari yang sedang dipilih; null bila tidak ada.
  int? _selected;

  int get _ceiling {
    if (widget.target > 0) return widget.target;
    final fromDays =
        widget.days.fold<int>(0, (m, d) => d.target > m ? d.target : m);
    return fromDays > 0 ? fromDays : 10000;
  }

  @override
  void didUpdateWidget(WeekChart old) {
    super.didUpdateWidget(old);
    // Data berganti (mis. pindah minggu): pilihan lama tidak relevan lagi.
    final s = _selected;
    if (s != null && (s >= widget.days.length || old.days != widget.days)) {
      _selected = null;
    }
  }

  void _onTap(double dx, double width) {
    final count = widget.days.length;
    if (count == 0 || width <= 0) return;
    final index = (dx / (width / count)).floor().clamp(0, count - 1);
    setState(() => _selected = _selected == index ? null : index);
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    final today = dateOnly(DateTime.now());
    return Column(
      children: [
        SizedBox(
          height: 190,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              // Seluruh kolom hari bisa diketuk, bukan hanya batangnya, supaya
              // hari dengan langkah sedikit atau 0 tetap mudah dipilih.
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) => _onTap(d.localPosition.dx, constraints.maxWidth),
              child: CustomPaint(
                painter: _BarsPainter(
                  values: [for (final d in days) d.steps.toDouble()],
                  labels: [
                    for (final d in days) '${formatInt(d.steps)} langkah',
                  ],
                  average: widget.average.toDouble(),
                  ceiling: _ceiling.toDouble(),
                  selectedIndex: _selected,
                  palette: context.colors,
                ),
              ),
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
                          ? context.colors.accent
                          : context.colors.ink,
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
    required this.labels,
    required this.average,
    required this.ceiling,
    required this.selectedIndex,
    required this.palette,
  });

  final List<double> values;
  final List<String> labels;
  final double average;
  final double ceiling;
  final int? selectedIndex;
  final AppPalette palette;

  /// Ruang kosong di atas area batang untuk gelembung angka, dipesan selalu
  /// agar tinggi batang tidak melompat saat pilihan berubah.
  static const double topInset = 30;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final plotHeight = size.height - topInset;

    var maxValue = ceiling;
    for (final v in values) {
      if (v > maxValue) maxValue = v;
    }
    if (average > maxValue) maxValue = average;
    if (maxValue <= 0) maxValue = 1;
    maxValue *= 1.08;

    final slot = size.width / values.length;
    final barWidth = slot * 0.62 > 36 ? 36.0 : slot * 0.62;
    final hasSelection = selectedIndex != null;

    // Posisi puncak batang tiap hari (dipakai juga untuk menaruh gelembung).
    final tops = List<double>.filled(values.length, size.height);

    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      var h = values[i] / maxValue * plotHeight;
      if (h < 3) h = 3; // tetap terlihat walau langkahnya baru sedikit
      tops[i] = size.height - h;

      // Saat ada pilihan, batang lain diredupkan agar yang dipilih menonjol.
      final isSelected = i == selectedIndex;
      final barPaint = Paint()
        ..color = hasSelection && !isSelected
            ? palette.accent.withValues(alpha: 0.4)
            : palette.accent;

      final left = i * slot + (slot - barWidth) / 2;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, tops[i], barWidth, h),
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
        ..color = palette.ink.withValues(alpha: 0.35)
        ..strokeWidth = 1,
    );

    // Garis rata-rata (putus-putus), pada skala yang sama dengan batang.
    if (average > 0) {
      final y = size.height - average / maxValue * plotHeight;
      final dash = Paint()
        ..color = palette.ink
        ..strokeWidth = 1;
      var x = 0.0;
      while (x < size.width) {
        canvas.drawLine(Offset(x, y), Offset(x + 3, y), dash);
        x += 6;
      }
    }

    // Gelembung angka untuk hari yang dipilih (digambar terakhir, di atas
    // semuanya).
    final s = selectedIndex;
    if (s != null && s >= 0 && s < values.length && s < labels.length) {
      _paintBubble(canvas, size, labels[s], s * slot + slot / 2, tops[s]);
    }
  }

  void _paintBubble(
    Canvas canvas,
    Size size,
    String text,
    double centerX,
    double barTop,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: AppText.body(12, weight: FontWeight.w700, color: palette.background),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    const padX = 8.0;
    const padY = 4.0;
    final w = tp.width + padX * 2;
    final h = tp.height + padY * 2;

    // Tengah di atas batang, tetapi jangan keluar dari tepi kiri/kanan chart.
    var left = centerX - w / 2;
    final maxLeft = size.width - w;
    left = maxLeft <= 0 ? 0 : left.clamp(0.0, maxLeft).toDouble();
    var top = barTop - h - 6;
    if (top < 0) top = 0;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, w, h),
        const Radius.circular(6),
      ),
      Paint()..color = palette.ink,
    );
    tp.paint(canvas, Offset(left + padX, top + padY));
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.average != average ||
      old.ceiling != ceiling ||
      old.selectedIndex != selectedIndex ||
      old.palette != palette ||
      old.values.toString() != values.toString();
}