import 'package:material_ui/material_ui.dart';

import '../core/constants/app_spacing.dart';
import '../core/theme/app_palette.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import 'category_avatar.dart';

/// Satu baris transaksi: ikon kategori, keterangan, metode bayar, nominal.
class TransactionItem extends StatelessWidget {
  const TransactionItem({
    super.key,
    required this.transaction,
    required this.category,
    this.onTap,
    this.showDate = false,
  });

  final TransactionModel transaction;
  final CategoryModel? category;
  final VoidCallback? onTap;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final title = t.note.isNotEmpty ? t.note : (category?.name ?? 'Transaksi');
    final subtitleParts = <String>[
      if (t.note.isNotEmpty) category?.name ?? 'Tanpa kategori',
      t.paymentMethod.label,
      if (showDate) DateFormatterId.dayMonth(t.date),
    ];
    final amountColor =
        t.isIncome ? context.palette.successText : context.colors.onSurface;
    final amountText = CurrencyFormatter.signed(t.amount, isIncome: t.isIncome);

    return Semantics(
      button: onTap != null,
      label: '$title, ${t.type.label} $amountText',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.sm - 2,
          ),
          child: Row(
            children: [
              CategoryAvatar(category: category),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleParts.join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    amountText,
                    style: context.text.titleSmall?.copyWith(
                      color: amountColor,
                      fontFeatures: AppTextStyles.tabularFigures,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
