import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/category_avatar.dart';
import '../../widgets/feedback.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/states.dart';
import 'add_transaction_screen.dart';
import 'widgets/payment_method_picker.dart';

/// Detail satu transaksi, dengan aksi ubah & hapus.
class TransactionDetailScreen extends ConsumerStatefulWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  ConsumerState<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState
    extends ConsumerState<TransactionDetailScreen> {
  bool _deleting = false;

  Future<void> _delete(TransactionModel t) async {
    final ok = await showConfirmDialog(
      context,
      title: AppStrings.deleteTransactionTitle,
      message: AppStrings.deleteTransactionBody,
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    final notifier = ref.read(transactionsProvider.notifier);
    // Tutup halaman lebih dulu agar tidak tampil "tidak ditemukan".
    showAppSnackBar(
      context,
      AppStrings.transactionDeleted,
      actionLabel: 'Urungkan',
      onAction: () => notifier.restore(t),
    );
    Navigator.of(context).pop();
    await notifier.remove(t.id);
  }

  void _edit(TransactionModel t) {
    Navigator.of(context).pushNamed(
      AppRoutes.addTransaction,
      arguments: AddTransactionArgs(initialType: t.type, existing: t),
    );
  }

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(transactionsProvider);
    final t = ref.watch(transactionByIdProvider(widget.transactionId));
    final category = t == null ? null : ref.watch(categoryMapProvider)[t.categoryId];

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.transactionDetail),
        actions: [
          if (t != null)
            IconButton(
              tooltip: AppStrings.edit,
              onPressed: () => _edit(t),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: txAsync.isLoading && t == null
          ? const LoadingState(itemCount: 3)
          : t == null
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Transaksi tidak ditemukan',
                  message: 'Transaksi ini mungkin sudah dihapus.',
                  actionLabel: 'Kembali',
                  onAction: () => Navigator.of(context).pop(),
                )
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  children: [
                    FadeSlideIn(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            children: [
                              CategoryAvatar(category: category, size: 64),
                              const SizedBox(height: AppSpacing.md),
                              _TypeBadge(isIncome: t.isIncome),
                              const SizedBox(height: AppSpacing.sm),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  CurrencyFormatter.signed(t.amount,
                                      isIncome: t.isIncome),
                                  style: context.text.displaySmall?.copyWith(
                                    color: t.isIncome
                                        ? context.palette.successText
                                        : context.colors.onSurface,
                                    fontFeatures: AppTextStyles.tabularFigures,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                t.note.isNotEmpty
                                    ? t.note
                                    : (category?.name ?? 'Transaksi'),
                                textAlign: TextAlign.center,
                                style: context.text.bodyLarge?.copyWith(
                                  color: context.palette.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FadeSlideIn(
                      index: 1,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          child: Column(
                            children: [
                              _DetailRow(
                                icon: Icons.category_outlined,
                                label: AppStrings.category,
                                value: category?.name ?? '-',
                              ),
                              _DetailRow(
                                icon: Icons.calendar_today_outlined,
                                label: AppStrings.date,
                                value: DateFormatterId.fullDate(t.date),
                              ),
                              _DetailRow(
                                icon: paymentMethodIcon(t.paymentMethod),
                                label: AppStrings.paymentMethod,
                                value: t.paymentMethod.label,
                              ),
                              _DetailRow(
                                icon: Icons.notes_rounded,
                                label: AppStrings.note,
                                value: t.note.isEmpty ? '-' : t.note,
                              ),
                              _DetailRow(
                                icon: Icons.schedule_rounded,
                                label: 'Dicatat',
                                value:
                                    '${DateFormatterId.shortDate(t.createdAt)}, '
                                    '${DateFormatterId.time(t.createdAt)} WIB',
                                isLast: t.updatedAt == t.createdAt,
                              ),
                              if (t.updatedAt != t.createdAt)
                                _DetailRow(
                                  icon: Icons.update_rounded,
                                  label: 'Diperbarui',
                                  value:
                                      '${DateFormatterId.shortDate(t.updatedAt)}, '
                                      '${DateFormatterId.time(t.updatedAt)} WIB',
                                  isLast: true,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(
                      label: AppStrings.editTransaction,
                      icon: Icons.edit_outlined,
                      onPressed: () => _edit(t),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PrimaryButton(
                      label: 'Hapus Transaksi',
                      icon: Icons.delete_outline_rounded,
                      variant: PrimaryButtonVariant.outlined,
                      isLoading: _deleting,
                      onPressed: _deleting ? null : () => _delete(t),
                    ),
                  ],
                ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.isIncome});

  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    final color = isIncome ? context.palette.successText : context.palette.danger;
    final soft = isIncome ? context.palette.successSoft : context.palette.dangerSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        isIncome ? AppStrings.income : AppStrings.expense,
        style: context.text.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: context.palette.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: context.palette.textMuted),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 110,
            child: Text(label, style: context.text.bodyMedium?.copyWith(
              color: context.palette.textMuted,
            )),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.text.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
