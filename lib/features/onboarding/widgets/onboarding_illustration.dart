import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../widgets/animations/fade_slide_in.dart';

enum OnboardingIllustrationType { record, budget, statistics }

/// Ilustrasi vektor sederhana tentang aktivitas keuangan sehari-hari
/// (dibuat dari widget, tanpa gambar eksternal).
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.type,
    this.size = 260,
  });

  final OnboardingIllustrationType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.brandSoft,
              ),
            ),
            Container(
              width: size * 0.62,
              height: size * 0.62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.55),
              ),
            ),
            Container(
              width: size * 0.36,
              height: size * 0.36,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(size * 0.1),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                switch (type) {
                  OnboardingIllustrationType.record =>
                    Icons.account_balance_wallet_outlined,
                  OnboardingIllustrationType.budget => Icons.pie_chart_outline,
                  OnboardingIllustrationType.statistics =>
                    Icons.insights_rounded,
                },
                size: size * 0.17,
                color: AppColors.secondary,
              ),
            ),
            ..._bubbles(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _bubbles(BuildContext context) {
    switch (type) {
      case OnboardingIllustrationType.record:
        return [
          Positioned(
            top: size * 0.08,
            left: 0,
            child: const FadeSlideIn(
              index: 1,
              child: _Bubble(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Uang saku',
                value: '+Rp1.500.000',
                positive: true,
              ),
            ),
          ),
          Positioned(
            bottom: size * 0.1,
            right: 0,
            child: const FadeSlideIn(
              index: 3,
              child: _Bubble(
                icon: Icons.restaurant_outlined,
                title: 'Makan di warung',
                value: '-Rp15.000',
              ),
            ),
          ),
          Positioned(
            top: size * 0.42,
            right: -4,
            child: const FadeSlideIn(
              index: 2,
              child: _Chip(label: 'QRIS'),
            ),
          ),
        ];
      case OnboardingIllustrationType.budget:
        return [
          Positioned(
            top: size * 0.06,
            right: 0,
            child: const FadeSlideIn(
              index: 1,
              child: _ProgressBubble(
                title: 'Makanan & Minuman',
                ratio: 0.72,
                color: AppColors.primary,
              ),
            ),
          ),
          Positioned(
            bottom: size * 0.08,
            left: 0,
            child: const FadeSlideIn(
              index: 2,
              child: _ProgressBubble(
                title: 'Pulsa & Internet',
                ratio: 0.9,
                color: AppColors.warning,
              ),
            ),
          ),
        ];
      case OnboardingIllustrationType.statistics:
        return [
          Positioned(
            top: size * 0.1,
            left: 0,
            child: const FadeSlideIn(index: 1, child: _MiniBars()),
          ),
          Positioned(
            bottom: size * 0.1,
            right: 0,
            child: const FadeSlideIn(
              index: 2,
              child: _Bubble(
                icon: Icons.two_wheeler_outlined,
                title: 'Bensin motor',
                value: '-Rp25.000',
              ),
            ),
          ),
          Positioned(
            top: size * 0.46,
            left: -4,
            child: const FadeSlideIn(index: 3, child: _Chip(label: 'GoPay')),
          ),
        ];
    }
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.palette.border),
        boxShadow: [
          BoxShadow(
            color: context.palette.cardShadow,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.icon,
    required this.title,
    required this.value,
    this.positive = false,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: context.palette.brandSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: context.colors.primary),
          ),
          const SizedBox(width: AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: context.text.labelSmall),
              Text(
                value,
                style: context.text.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: positive
                      ? context.palette.successText
                      : context.colors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressBubble extends StatelessWidget {
  const _ProgressBubble({
    required this.title,
    required this.ratio,
    required this.color,
  });

  final String title;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: SizedBox(
        width: 130,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall,
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${(ratio * 100).round()}% terpakai',
              style: context.text.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniBars extends StatelessWidget {
  const _MiniBars();

  @override
  Widget build(BuildContext context) {
    const heights = [18.0, 30.0, 22.0, 38.0, 26.0];
    return _Card(
      child: SizedBox(
        height: 40,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < heights.length; i++) ...[
              Container(
                width: 8,
                height: heights[i],
                decoration: BoxDecoration(
                  color: i == 3 ? AppColors.primary : AppColors.secondary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              if (i < heights.length - 1) const SizedBox(width: 5),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: context.text.labelMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
