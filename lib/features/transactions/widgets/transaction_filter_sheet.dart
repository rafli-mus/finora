import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/category_model.dart';
import '../../../models/transaction_type.dart';
import '../../../providers/category_provider.dart';
import '../../../providers/core_providers.dart';
import '../../../providers/transaction_filter_provider.dart';
import '../../../widgets/category_avatar.dart';
import '../../../widgets/primary_button.dart';

/// Membuka bottom sheet filter kategori & tanggal.
Future<void> showTransactionFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _FilterSheet(),
  );
}

enum _QuickRange { today, last7, thisMonth, lastMonth, custom }

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late Set<String> _categories;
  DateTime? _start;
  DateTime? _end;

  @override
  void initState() {
    super.initState();
    final f = ref.read(transactionFilterProvider);
    _categories = {...f.categoryIds};
    _start = f.start;
    _end = f.endInclusive;
  }

  void _applyQuick(_QuickRange r) {
    final today = ref.read(clockProvider).today();
    setState(() {
      switch (r) {
        case _QuickRange.today:
          _start = today;
          _end = today;
        case _QuickRange.last7:
          _start = DateTime(today.year, today.month, today.day - 6);
          _end = today;
        case _QuickRange.thisMonth:
          _start = DateUtilsId.startOfMonth(today);
          _end = today;
        case _QuickRange.lastMonth:
          final s = DateUtilsId.addMonths(today, -1);
          _start = s;
          _end = DateTime(s.year, s.month + 1, 0);
        case _QuickRange.custom:
          break;
      }
    });
  }

  Future<void> _pickCustom() async {
    final today = ref.read(clockProvider).today();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: (_start != null && _end != null)
          ? DateTimeRange(start: _start!, end: _end!)
          : DateTimeRange(
              start: DateUtilsId.startOfMonth(today),
              end: today,
            ),
      helpText: 'Pilih rentang tanggal',
      saveText: 'Pilih',
      cancelText: 'Batal',
    );
    if (picked != null) {
      setState(() {
        _start = DateUtilsId.dateOnly(picked.start);
        _end = DateUtilsId.dateOnly(picked.end);
      });
    }
  }

  void _apply() {
    final n = ref.read(transactionFilterProvider.notifier);
    n.setCategories(_categories);
    n.setDateRange(_start, _end);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final expense = ref.watch(categoriesByTypeProvider(TransactionType.expense));
    final income = ref.watch(categoriesByTypeProvider(TransactionType.income));
    final hasRange = _start != null && _end != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (context, scroll) => Column(
          children: [
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  0,
                  AppSpacing.page,
                  AppSpacing.md,
                ),
                children: [
                  Text('Filter Transaksi', style: context.text.titleLarge),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Rentang tanggal', style: context.text.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final (r, label) in const [
                        (_QuickRange.today, 'Hari ini'),
                        (_QuickRange.last7, '7 hari terakhir'),
                        (_QuickRange.thisMonth, 'Bulan ini'),
                        (_QuickRange.lastMonth, 'Bulan lalu'),
                      ])
                        ActionChip(
                          label: Text(label),
                          onPressed: () => _applyQuick(r),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.calendar_month_outlined, size: 18),
                        label: const Text('Pilih tanggal'),
                        onPressed: _pickCustom,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: context.palette.brandSoft,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.date_range_outlined,
                            color: context.colors.primary, size: 20),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            hasRange
                                ? DateFormatterId.range(_start!, _end!)
                                : 'Semua tanggal',
                            style: context.text.bodyMedium,
                          ),
                        ),
                        if (hasRange)
                          IconButton(
                            tooltip: 'Hapus rentang tanggal',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => setState(() {
                              _start = null;
                              _end = null;
                            }),
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _CategorySection(
                    title: 'Kategori pengeluaran',
                    categories: expense,
                    selected: _categories,
                    onToggle: _toggle,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _CategorySection(
                    title: 'Kategori pemasukan',
                    categories: income,
                    selected: _categories,
                    onToggle: _toggle,
                  ),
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
                child: Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Atur ulang',
                        variant: PrimaryButtonVariant.outlined,
                        onPressed: () => setState(() {
                          _categories = {};
                          _start = null;
                          _end = null;
                        }),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: PrimaryButton(label: 'Terapkan', onPressed: _apply),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggle(String id) => setState(() {
        if (!_categories.remove(id)) _categories.add(id);
      });
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.title,
    required this.categories,
    required this.selected,
    required this.onToggle,
  });

  final String title;
  final List<CategoryModel> categories;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.text.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final c in categories)
              FilterChip(
                selected: selected.contains(c.id),
                onSelected: (_) => onToggle(c.id),
                avatar: CategoryAvatar(category: c, size: 24),
                label: Text(c.name),
              ),
          ],
        ),
      ],
    );
  }
}
