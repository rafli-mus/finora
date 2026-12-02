import 'package:material_ui/material_ui.dart';

import '../core/constants/app_spacing.dart';

/// Progress bar membulat yang beranimasi dari 0 ke [value].
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.trackColor,
    this.height = 8,
    this.semanticLabel,
  });

  /// Nilai 0..1 (nilai di atas 1 ditampilkan penuh).
  final double value;
  final Color color;
  final Color trackColor;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(value * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: AppDurations.slow,
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => LayoutBuilder(
          builder: (context, constraints) {
            final width =
                constraints.maxWidth.isFinite ? constraints.maxWidth : 0.0;
            final radius = BorderRadius.circular(AppRadius.pill);
            return Container(
              width: width,
              height: height,
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(color: trackColor, borderRadius: radius),
              child: Container(
                width: width * v,
                height: height,
                decoration: BoxDecoration(color: color, borderRadius: radius),
              ),
            );
          },
        ),
      ),
    );
  }
}
