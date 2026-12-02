import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/note_suggestions.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/thousands_input_formatter.dart';
import '../../core/utils/validators.dart';
import '../../models/finance_summary.dart';
import '../../models/payment_method.dart';
import '../../models/transaction_model.dart';
import '../../models/transaction_type.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/core_providers.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/finance_calculator.dart';
import '../../widgets/category_editor_sheet.dart';
import '../../widgets/feedback.dart';
import '../../widgets/primary_button.dart';
import 'widgets/category_picker.dart';
import 'widgets/payment_method_picker.dart';

/// Argumen halaman Tambah/Ubah Transaksi.
class AddTransactionArgs {
  const AddTransactionArgs({
    this.initialType = TransactionType.expense,
    this.existing,
  });

  final TransactionType initialType;

  /// Jika diisi, halaman berfungsi sebagai "Ubah Transaksi".
  final TransactionModel? existing;
}

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.args = const AddTransactionArgs()});

  final AddTransactionArgs args;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();

  late TransactionType _type;
  String? _categoryId;
  PaymentMethod _method = PaymentMethod.cash;
  late DateTime _date;
  bool _saving = false;
  bool _submitted = false;

  TransactionModel? get _existing => widget.args.existing;
  bool get _isEdit => _existing != null;

  @override
  void initState() {
    super.initState();
    final e = _existing;
    final today = ref.read(clockProvider).today();
    if (e != null) {
      _type = e.type;
      _categoryId = e.categoryId;
      _method = e.paymentMethod;
      _date = e.date;
      _amount.text = CurrencyFormatter.formatNumber(e.amount);
      _note.text = e.note;
    } else {
      _type = widget.args.initialType;
      _date = today;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _setType(TransactionType type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      final current = ref.read(categoryMapProvider)[_categoryId];
      if (current != null && current.type != type) _categoryId = null;
    });
  }

  Future<void> _pickDate() async {
    final today = ref.read(clockProvider).today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(2000),
      lastDate: today,
      helpText: 'Pilih tanggal transaksi',
      cancelText: AppStrings.cancel,
      confirmText: 'Pilih',
    );
    if (picked != null) setState(() => _date = DateUtilsId.dateOnly(picked));
  }

  Future<void> _addCategory() async {
    final created = await showCategoryEditorSheet(context, type: _type);
    if (created != null && mounted) setState(() => _categoryId = created.id);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    final today = ref.read(clockProvider).today();
    final formOk = _formKey.currentState?.validate() ?? false;
    final categoryError = Validators.category(_categoryId);
    final dateError = Validators.date(_date, today);
    if (!formOk || categoryError != null || dateError != null) {
      showAppSnackBar(
        context,
        categoryError ?? dateError ?? 'Periksa kembali isian form',
        type: FeedbackType.error,
      );
      return;
    }

    setState(() => _saving = true);
    final amount = CurrencyFormatter.parse(_amount.text)!;
    final notifier = ref.read(transactionsProvider.notifier);
    try {
      final TransactionModel saved;
      if (_isEdit) {
        saved = await notifier.edit(_existing!.copyWith(
          type: _type,
          amount: amount,
          categoryId: _categoryId,
          paymentMethod: _method,
          date: _date,
          note: _note.text,
        ));
      } else {
        saved = await notifier.add(
          type: _type,
          amount: amount,
          categoryId: _categoryId!,
          paymentMethod: _method,
          date: _date,
          note: _note.text,
        );
      }
      if (!mounted) return;
      final warning = await _budgetWarning(saved);
      if (!mounted) return;
      showAppSnackBar(
        context,
        warning ??
            (_isEdit ? AppStrings.transactionUpdated : AppStrings.transactionSaved),
        type: warning == null ? FeedbackType.success : FeedbackType.warning,
      );
      Navigator.of(context).pop(saved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppSnackBar(context, AppStrings.genericError, type: FeedbackType.error);
    }
  }

  /// Mengecek apakah pengeluaran ini membuat anggaran kategori bulan
  /// tersebut hampir habis atau terlampaui.
  Future<String?> _budgetWarning(TransactionModel t) async {
    final settings = ref.read(settingsProvider);
    if (!t.isExpense || !settings.notificationsEnabled) return null;
    final userId = t.userId;
    final budgets = await ref
        .read(budgetRepositoryProvider)
        .getForMonth(userId, t.date.year, t.date.month);
    final relevant = budgets.where((b) => b.categoryId == t.categoryId);
    if (relevant.isEmpty) return null;
    final all = ref.read(transactionsProvider).value ?? const [];
    final overview = FinanceCalculator.budgetOverview(
      budgets: relevant.toList(),
      monthTransactions: FinanceCalculator.inMonth(all, t.date),
      thresholdPercent: settings.budgetAlertThreshold,
    );
    if (overview.categories.isEmpty) return null;
    final usage = overview.categories.first.usage;
    final name = ref.read(categoryMapProvider)[t.categoryId]?.name ?? 'kategori';
    ref.invalidate(budgetsProvider);
    return switch (usage.status) {
      BudgetStatus.over =>
        'Tersimpan. Anggaran $name terlampaui (${usage.percent}%).',
      BudgetStatus.warning =>
        'Tersimpan. Anggaran $name sudah terpakai ${usage.percent}%.',
      BudgetStatus.safe => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesByTypeProvider(_type));
    final today = ref.watch(clockProvider).today();
    final suggestions = NoteSuggestions.byCategory[_categoryId] ?? const <String>[];
    final isIncome = _type.isIncome;
    final accent = isIncome ? context.palette.successText : context.colors.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? AppStrings.editTransaction : AppStrings.addTransaction),
        leading: IconButton(
          tooltip: 'Tutup',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.xs,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<TransactionType>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: TransactionType.expense,
                          label: Text(AppStrings.expense),
                          icon: Icon(Icons.arrow_upward_rounded),
                        ),
                        ButtonSegment(
                          value: TransactionType.income,
                          label: Text(AppStrings.income),
                          icon: Icon(Icons.arrow_downward_rounded),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (s) => _setType(s.first),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Nominal
                  Text(AppStrings.amount, style: context.text.labelMedium),
                  const SizedBox(height: AppSpacing.xs),
                  TextFormField(
                    controller: _amount,
                    autofocus: !_isEdit,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsInputFormatter()],
                    validator: Validators.amount,
                    autovalidateMode: _submitted
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,
                    style: context.text.headlineMedium?.copyWith(
                      color: accent,
                      fontFeatures: AppTextStyles.tabularFigures,
                    ),
                    decoration: InputDecoration(
                      hintText: '0',
                      prefixText: 'Rp ',
                      prefixStyle: context.text.headlineMedium?.copyWith(
                        color: context.palette.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final v in NoteSuggestions.quickAmounts)
                        ActionChip(
                          label: Text(CurrencyFormatter.compact(v)),
                          tooltip: CurrencyFormatter.format(v),
                          onPressed: () => setState(() {
                            _amount.text = CurrencyFormatter.formatNumber(v);
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Kategori
                  Row(
                    children: [
                      Expanded(
                        child: Text(AppStrings.category,
                            style: context.text.labelMedium),
                      ),
                      TextButton.icon(
                        onPressed: _addCategory,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Kategori baru'),
                      ),
                    ],
                  ),
                  CategoryPicker(
                    categories: categories,
                    selectedId: _categoryId,
                    onSelected: (id) => setState(() => _categoryId = id),
                  ),
                  if (_submitted && _categoryId == null)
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

                  // Tanggal
                  Text(AppStrings.date, style: context.text.labelMedium),
                  const SizedBox(height: AppSpacing.xs),
                  _DateField(
                    date: _date,
                    today: today,
                    onTap: _pickDate,
                    onQuick: (d) => setState(() => _date = d),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Metode pembayaran
                  Text(AppStrings.paymentMethod, style: context.text.labelMedium),
                  const SizedBox(height: AppSpacing.xs),
                  PaymentMethodPicker(
                    selected: _method,
                    onSelected: (m) => setState(() => _method = m),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(AppStrings.paymentDisclaimer, style: context.text.bodySmall),
                  const SizedBox(height: AppSpacing.lg),

                  // Catatan
                  Text(AppStrings.note, style: context.text.labelMedium),
                  const SizedBox(height: AppSpacing.xs),
                  TextFormField(
                    controller: _note,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Makan di warung',
                      counterText: '',
                    ),
                  ),
                  if (suggestions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final s in suggestions)
                          ActionChip(
                            label: Text(s),
                            onPressed: () => setState(() => _note.text = s),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.xs,
                  AppSpacing.page,
                  AppSpacing.md,
                ),
                child: PrimaryButton(
                  label: _isEdit ? AppStrings.saveChanges : AppStrings.saveTransaction,
                  icon: Icons.check_rounded,
                  isLoading: _saving,
                  onPressed: _saving ? null : _save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.date,
    required this.today,
    required this.onTap,
    required this.onQuick,
  });

  final DateTime date;
  final DateTime today;
  final VoidCallback onTap;
  final ValueChanged<DateTime> onQuick;

  @override
  Widget build(BuildContext context) {
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: context.isDark
              ? Theme.of(context).colorScheme.surfaceContainerHigh
              : context.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(color: context.palette.border),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 20, color: context.palette.textMuted),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      DateFormatterId.fullDate(date),
                      style: context.text.bodyLarge,
                    ),
                  ),
                  Icon(Icons.expand_more_rounded,
                      color: context.palette.textMuted),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: const Text('Hari ini'),
              selected: DateUtilsId.isSameDay(date, today),
              onSelected: (_) => onQuick(today),
            ),
            ChoiceChip(
              label: const Text('Kemarin'),
              selected: DateUtilsId.isSameDay(date, yesterday),
              onSelected: (_) => onQuick(yesterday),
            ),
          ],
        ),
      ],
    );
  }
}
