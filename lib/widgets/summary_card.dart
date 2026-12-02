import 'package:material_ui/material_ui.dart';

import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_palette.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/currency_formatter.dart';

/// Kartu ringkasan nominal dengan ikon (dasar untuk [IncomeCard] dan
/// [ExpenseCard]).
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.label,
    required this.amount,
    required this.icon,
    required this.accent,
    required this.accentSoft,
    this.caption,
    this.hidden = false,
    this.onTap,
  });

  final String label;
  final int amount;
  final IconData icon;
  final Color accent;
  final Color accentSoft;
  final String? caption;
  final bool hidden;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final value = hidden ? 'Rp•••••' : CurrencyFormatter.format(amount);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: accentSoft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(icon, color: accent, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  semanticsLabel: '$label $value',
                  style: context.text.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTextStyles.tabularFigures,
                  ),
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: 2),
                Text(
                  caption!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelSmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu total pemasukan.
class IncomeCard extends StatelessWidget {
  const IncomeCard({
    super.key,
    required this.amount,
    this.caption,
    this.hidden = false,
    this.onTap,
  });

  final int amount;
  final String? caption;
  final bool hidden;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SummaryCard(
        label: AppStrings.income,
        amount: amount,
        icon: Icons.arrow_downward_rounded,
        accent: context.palette.success,
        accentSoft: context.palette.successSoft,
        caption: caption,
        hidden: hidden,
        onTap: onTap,
      );
}

/// Kartu total pengeluaran.
class ExpenseCard extends StatelessWidget {
  const ExpenseCard({
    super.key,
    required this.amount,
    this.caption,
    this.hidden = false,
    this.onTap,
  });

  final int amount;
  final String? caption;
  final bool hidden;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SummaryCard(
        label: AppStrings.expense,
        amount: amount,
        icon: Icons.arrow_upward_rounded,
        accent: context.palette.danger,
        accentSoft: context.palette.dangerSoft,
        caption: caption,
        hidden: hidden,
        onTap: onTap,
      );
}
