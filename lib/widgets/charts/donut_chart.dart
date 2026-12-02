import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';

/// Satu irisan donat.
class DonutSlice {
  const DonutSlice({
    required this.value,
    required this.color,
    required this.label,
  });

  final int value;
  final Color color;
  final String label;
}

/// Grafik donat beranimasi untuk porsi pengeluaran per kategori.
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.slices,
    required this.center,
    this.size = 180,
    this.strokeWidth = 22,
    this.trackColor,
  });

  final List<DonutSlice> slices;
  final Widget center;
  final double size;
  final double strokeWidth;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<int>(0, (s, e) => s + e.value);
    final semantic = slices
        .map((s) => '${s.label} ${total == 0 ? 0 : (s.value * 100 / total).round()}%')
        .join(', ');
    return Semantics(
      label: 'Grafik porsi pengeluaran: $semantic',
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          key: ValueKey(Object.hashAll(slices.map((s) => s.value))),
          tween: Tween(begin: 0, end: 1),
          duration: AppDurations.chart,
          curve: Curves.easeOutCubic,
          builder: (context, progress, child) => CustomPaint(
            painter: _DonutPainter(
              slices: slices,
              total: total,
              progress: progress,
              strokeWidth: strokeWidth,
              trackColor:
                  trackColor ?? Theme.of(context).colorScheme.surfaceContainer,
            ),
            child: child,
          ),
          child: Center(child: center),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.slices,
    required this.total,
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
  });

  final List<DonutSlice> slices;
  final int total;
  final double progress;
  final double strokeWidth;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (math.min(size.width, size.height) - strokeWidth) / 2,
    );
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    if (total <= 0) return;

    const gapRadians = 0.035;
    var start = -math.pi / 2;
    final sweepTotal = math.pi * 2 * progress;
    for (final s in slices) {
      if (s.value <= 0) continue;
      final sweep = sweepTotal * s.value / total;
      final visible = slices.length > 1 ? sweep - gapRadians : sweep;
      if (visible > 0) {
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt
          ..color = s.color;
        canvas.drawArc(rect, start, visible, false, paint);
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.progress != progress || old.total != total || old.slices != slices;
}
