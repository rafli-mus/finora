import 'package:material_ui/material_ui.dart';

import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_palette.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/currency_formatter.dart';
import '../models/category_model.dart';
import '../models/finance_summary.dart';
import 'animated_progress_bar.dart';
import 'category_avatar.dart';

/// Warna & label sesuai status anggaran.
extension BudgetStatusStyle on BudgetStatus {
  Color color(BuildContext context) => switch (this) {
        BudgetStatus.safe => context.colors.primary,
        BudgetStatus.warning => context.palette.warning,
        BudgetStatus.over => context.palette.danger,
      };

  Color softColor(BuildContext context) => switch (this) {
        BudgetStatus.safe => context.palette.brandSoft,
        BudgetStatus.warning => context.palette.warningSoft,
        BudgetStatus.over => context.palette.dangerSoft,
      };

  String get label => switch (this) {
        BudgetStatus.safe => AppStrings.budgetSafe,
        BudgetStatus.warning => AppStrings.budgetNearLimit,
        BudgetStatus.over => AppStrings.budgetOver,
      };

  IconData get icon => switch (this) {
        BudgetStatus.safe => Icons.check_circle_outline,
        BudgetStatus.warning => Icons.warning_amber_rounded,
        BudgetStatus.over => Icons.error_outline,
      };
}

/// Lencana status anggaran (Aman / Hampir habis / Terlampaui).
class BudgetStatusBadge extends StatelessWidget {
  const BudgetStatusBadge({super.key, required this.status});

  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.color(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.softColor(context),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: context.text.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu progres anggaran per kategori.
class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    super.key,
    required this.category,
    required this.usage,
    this.onTap,
  });

  final CategoryModel? category;
  final BudgetUsage usage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = usage.status.color(context);
    final remaining = usage.remaining;
    final remainingText = remaining >= 0
        ? 'Sisa ${CurrencyFormatter.format(remaining)}'
        : 'Lebih ${CurrencyFormatter.format(-remaining)}';
    final name = category?.name ?? 'Kategori dihapus';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Row(
                children: [
                  CategoryAvatar(category: category, size: 40),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${CurrencyFormatter.format(usage.spent)} dari '
                          '${CurrencyFormatter.format(usage.limit)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            fontFeatures: AppTextStyles.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${usage.percent}%',
                    style: context.text.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedProgressBar(
                value: usage.ratio,
                color: color,
                trackColor: usage.status.softColor(context),
                semanticLabel: 'Pemakaian anggaran $name',
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  BudgetStatusBadge(status: usage.status),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      remainingText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelMedium?.copyWith(
                        color: remaining >= 0
                            ? context.palette.textMuted
                            : context.palette.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
