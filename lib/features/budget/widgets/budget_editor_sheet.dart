import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/thousands_input_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../models/transaction_type.dart';
import '../../../providers/category_provider.dart';
import '../../../widgets/category_avatar.dart';
import '../../../widgets/primary_button.dart';

/// Hasil sheet nominal anggaran.
class BudgetSheetResult {
  const BudgetSheetResult.save(int this.amount) : delete = false;
  const BudgetSheetResult.delete()
      : amount = null,
        delete = true;

  final int? amount;
  final bool delete;
}

/// Sheet untuk mengisi/mengubah nominal anggaran.
Future<BudgetSheetResult?> showBudgetAmountSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  int? initialAmount,
  bool canDelete = false,
}) {
  return showModalBottomSheet<BudgetSheetResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AmountSheet(
      title: title,
      subtitle: subtitle,
      initialAmount: initialAmount,
      canDelete: canDelete,
    ),
  );
}

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({
    required this.title,
    this.subtitle,
    this.initialAmount,
    this.canDelete = false,
  });

  final String title;
  final String? subtitle;
  final int? initialAmount;
  final bool canDelete;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount = TextEditingController(
    text: widget.initialAmount == null
        ? ''
        : CurrencyFormatter.formatNumber(widget.initialAmount!),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context)
        .pop(BudgetSheetResult.save(CurrencyFormatter.parse(_amount.text)!));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: context.text.titleLarge),
              if (widget.subtitle != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(widget.subtitle!, style: context.text.bodySmall),
              ],
              const SizedBox(height: AppSpacing.lg),
              _AmountField(controller: _amount, autofocus: true),
              const SizedBox(height: AppSpacing.sm),
              _QuickAmounts(controller: _amount),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(label: 'Simpan Anggaran', onPressed: _save),
              if (widget.canDelete) ...[
                const SizedBox(height: AppSpacing.sm),
                PrimaryButton(
                  label: 'Hapus Anggaran',
                  variant: PrimaryButtonVariant.outlined,
                  icon: Icons.delete_outline_rounded,
                  onPressed: () => Navigator.of(context)
                      .pop(const BudgetSheetResult.delete()),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({required this.controller, this.autofocus = false});

  final TextEditingController controller;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      inputFormatters: [ThousandsInputFormatter()],
      validator: Validators.amount,
      style: context.text.headlineSmall?.copyWith(
        fontFeatures: AppTextStyles.tabularFigures,
      ),
      decoration: InputDecoration(
        labelText: 'Nominal anggaran',
        hintText: '0',
        prefixText: 'Rp ',
        prefixStyle: context.text.headlineSmall?.copyWith(
          color: context.palette.textMuted,
        ),
      ),
    );
  }
}

class _QuickAmounts extends StatelessWidget {
  const _QuickAmounts({required this.controller});

  final TextEditingController controller;

  static const List<int> _values = [100000, 250000, 500000, 1000000, 2000000];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final v in _values)
          ActionChip(
            label: Text(CurrencyFormatter.compact(v)),
            tooltip: CurrencyFormatter.format(v),
            onPressed: () => controller.text = CurrencyFormatter.formatNumber(v),
          ),
      ],
    );
  }
}

/// Hasil penambahan anggaran kategori.
class CategoryBudgetInput {
  const CategoryBudgetInput({required this.categoryId, required this.amount});

  final String categoryId;
  final int amount;
}

/// Sheet untuk memilih kategori pengeluaran + nominal anggaran.
Future<CategoryBudgetInput?> showAddCategoryBudgetSheet(
  BuildContext context, {
  required Set<String> excludedIds,
}) {
  return showModalBottomSheet<CategoryBudgetInput>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AddCategoryBudgetSheet(excludedIds: excludedIds),
  );
}

class _AddCategoryBudgetSheet extends ConsumerStatefulWidget {
  const _AddCategoryBudgetSheet({required this.excludedIds});

  final Set<String> excludedIds;

  @override
  ConsumerState<_AddCategoryBudgetSheet> createState() =>
      _AddCategoryBudgetSheetState();
}

class _AddCategoryBudgetSheetState
    extends ConsumerState<_AddCategoryBudgetSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  String? _categoryId;
  bool _showCategoryError = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final ok = _formKey.currentState?.validate() ?? false;
    setState(() => _showCategoryError = _categoryId == null);
    if (!ok || _categoryId == null) return;
    Navigator.of(context).pop(CategoryBudgetInput(
      categoryId: _categoryId!,
      amount: CurrencyFormatter.parse(_amount.text)!,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final available = ref
        .watch(categoriesByTypeProvider(TransactionType.expense))
        .where((c) => !widget.excludedIds.contains(c.id))
        .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tambah anggaran kategori', style: context.text.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              Text('Kategori pengeluaran', style: context.text.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              if (available.isEmpty)
                Text(
                  'Semua kategori pengeluaran sudah memiliki anggaran.',
                  style: context.text.bodyMedium,
                )
              else
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final c in available)
                      ChoiceChip(
                        selected: _categoryId == c.id,
                        onSelected: (_) => setState(() {
                          _categoryId = c.id;
                          _showCategoryError = false;
                        }),
                        avatar: CategoryAvatar(category: c, size: 24),
                        label: Text(c.name),
                      ),
                  ],
                ),
              if (_showCategoryError)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    'Kategori wajib dipilih',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              _AmountField(controller: _amount),
              const SizedBox(height: AppSpacing.sm),
              _QuickAmounts(controller: _amount),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: 'Simpan Anggaran',
                onPressed: available.isEmpty ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
