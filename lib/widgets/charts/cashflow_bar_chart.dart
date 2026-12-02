import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/finance_summary.dart';

/// Grafik batang berpasangan Pemasukan vs Pengeluaran dengan animasi tumbuh.
///
/// Ketuk batang untuk melihat detail nominal bucket tersebut.
class CashflowBarChart extends StatefulWidget {
  const CashflowBarChart({
    super.key,
    required this.buckets,
    this.height = 200,
    this.highlightLast = true,
  });

  final List<ChartBucket> buckets;
  final double height;

  /// Sorot bucket terakhir (periode berjalan) secara default.
  final bool highlightLast;

  @override
  State<CashflowBarChart> createState() => _CashflowBarChartState();
}

class _CashflowBarChartState extends State<CashflowBarChart> {
  int? _selected;

  @override
  void didUpdateWidget(covariant CashflowBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected != null && _selected! >= widget.buckets.length) {
      _selected = null;
    }
  }

  int? get _effectiveSelected {
    if (_selected != null) return _selected;
    if (!widget.highlightLast || widget.buckets.isEmpty) return null;
    // Default: bucket terakhir yang memiliki data.
    for (var i = widget.buckets.length - 1; i >= 0; i--) {
      final b = widget.buckets[i];
      if (b.income > 0 || b.expense > 0) return i;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDark;
    final incomeColor =
        isDark ? const Color(0xFFB9D7B0) : context.colors.primary;
    final expenseColor =
        isDark ? const Color(0xFF4E7A6A) : const Color(0xFFB9D7B0);
    final selected = _effectiveSelected;
    final selectedBucket =
        selected == null ? null : widget.buckets[selected];

    final semantic = widget.buckets
        .map((b) =>
            '${b.label}: pemasukan ${CurrencyFormatter.format(b.income)}, '
            'pengeluaran ${CurrencyFormatter.format(b.expense)}')
        .join('; ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _Legend(color: incomeColor, label: AppStrings.income),
            const SizedBox(width: AppSpacing.md),
            _Legend(color: expenseColor, label: AppStrings.expense),
            const Spacer(),
            if (selectedBucket != null)
              Flexible(
                child: Text(
                  selectedBucket.label,
                  style: context.text.labelMedium?.copyWith(
                    color: palette.textMuted,
                  ),
                ),
              ),
          ],
        ),
        if (selectedBucket != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  '+${CurrencyFormatter.format(selectedBucket.income)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall?.copyWith(color: palette.successText),
                ),
              ),
              Expanded(
                child: Text(
                  '-${CurrencyFormatter.format(selectedBucket.expense)}',
                  maxLines: 1,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall?.copyWith(color: palette.danger),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          label: 'Grafik arus kas. $semantic',
          child: SizedBox(
            height: widget.height,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) {
                    if (widget.buckets.isEmpty) return;
                    final slot =
                        constraints.maxWidth / widget.buckets.length;
                    final index = (details.localPosition.dx / slot)
                        .floor()
                        .clamp(0, widget.buckets.length - 1);
                    setState(() => _selected = index);
                  },
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(widget.buckets.length),
                    tween: Tween(begin: 0, end: 1),
                    duration: AppDurations.chart,
                    curve: Curves.easeOutCubic,
                    builder: (context, progress, _) => CustomPaint(
                      size: Size(constraints.maxWidth, widget.height),
                      painter: _BarPainter(
                        buckets: widget.buckets,
                        progress: progress,
                        incomeColor: incomeColor,
                        expenseColor: expenseColor,
                        gridColor: palette.border,
                        labelStyle: context.text.labelSmall!,
                        selectedIndex: selected,
                        selectedBg: palette.brandSoft,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: context.text.labelMedium),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.buckets,
    required this.progress,
    required this.incomeColor,
    required this.expenseColor,
    required this.gridColor,
    required this.labelStyle,
    required this.selectedIndex,
    required this.selectedBg,
  });

  final List<ChartBucket> buckets;
  final double progress;
  final Color incomeColor;
  final Color expenseColor;
  final Color gridColor;
  final TextStyle labelStyle;
  final int? selectedIndex;
  final Color selectedBg;

  static const double _labelArea = 22;

  @override
  void paint(Canvas canvas, Size size) {
    if (buckets.isEmpty) return;
    final chartHeight = size.height - _labelArea;
    final maxValue = buckets.fold<int>(
      0,
      (m, b) => math.max(m, math.max(b.income, b.expense)),
    );
    final double scaleMax = maxValue == 0 ? 1 : maxValue * 1.1;

    // Garis bantu horizontal.
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = chartHeight * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final slot = size.width / buckets.length;
    final barWidth = math.min(14.0, slot * 0.28);
    final gap = math.min(4.0, slot * 0.06);

    for (var i = 0; i < buckets.length; i++) {
      final b = buckets[i];
      final center = slot * i + slot / 2;

      if (i == selectedIndex) {
        final bg = RRect.fromRectAndRadius(
          Rect.fromLTWH(slot * i + 2, 0, slot - 4, chartHeight),
          const Radius.circular(10),
        );
        canvas.drawRRect(bg, Paint()..color = selectedBg.withValues(alpha: 0.6));
      }

      void bar(double left, int value, Color color) {
        final h = chartHeight * (value / scaleMax) * progress;
        if (h <= 0) return;
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(left, chartHeight - h, barWidth, h),
          topLeft: Radius.circular(barWidth / 2),
          topRight: Radius.circular(barWidth / 2),
        );
        canvas.drawRRect(rect, Paint()..color = color);
      }

      bar(center - barWidth - gap / 2, b.income, incomeColor);
      bar(center + gap / 2, b.expense, expenseColor);

      final tp = TextPainter(
        text: TextSpan(
          text: b.label,
          style: labelStyle.copyWith(
            fontWeight: i == selectedIndex ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: slot);
      tp.paint(
        canvas,
        Offset(center - tp.width / 2, chartHeight + 6),
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.progress != progress ||
      old.buckets != buckets ||
      old.selectedIndex != selectedIndex ||
      old.incomeColor != incomeColor ||
      old.gridColor != gridColor;
}
