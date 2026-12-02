import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../models/category_model.dart';
import '../../../models/finance_summary.dart';
import '../../../services/finance_calculator.dart';

/// Banner peringatan jika ada anggaran yang hampir habis/terlampaui.
class BudgetAlertBanner extends StatelessWidget {
  const BudgetAlertBanner({
    super.key,
    required this.overview,
    required this.categories,
    required this.onTap,
  });

  final BudgetOverview overview;
  final Map<String, CategoryModel> categories;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final over = overview.categories
        .where((c) => c.usage.status == BudgetStatus.over)
        .toList();
    final totalOver = overview.totalUsage?.status == BudgetStatus.over;
    final isOver = over.isNotEmpty || totalOver;
    final color = isOver ? palette.danger : palette.warning;
    final soft = isOver ? palette.dangerSoft : palette.warningSoft;

    final names = overview.categories
        .where((c) => c.usage.status != BudgetStatus.safe)
        .map((c) => categories[c.budget.categoryId]?.name)
        .whereType<String>()
        .take(2)
        .join(', ');

    final title = isOver ? 'Ada anggaran yang terlampaui' : 'Anggaran hampir habis';
    final message = names.isEmpty
        ? 'Total anggaran bulan ini perlu diperhatikan.'
        : 'Cek kategori $names${overview.alertCount > 2 ? ', dan lainnya' : ''}.';

    return Material(
      color: soft,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              Icon(
                isOver ? Icons.error_outline : Icons.warning_amber_rounded,
                color: color,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.text.titleSmall?.copyWith(color: color),
                    ),
                    Text(message, style: context.text.bodySmall),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
