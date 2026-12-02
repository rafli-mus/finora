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
import '../../models/transaction_type.dart';
import '../../providers/category_provider.dart';
import '../../providers/core_providers.dart';
import '../../providers/transaction_filter_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/finance_calculator.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/feedback.dart';
import '../../widgets/states.dart';
import '../../widgets/transaction_item.dart';
import 'add_transaction_screen.dart';
import 'widgets/transaction_filter_sheet.dart';

/// Daftar seluruh transaksi dengan pencarian, filter, dan pengelompokan
/// per tanggal.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(transactionFilterProvider).query;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<bool> _confirmDelete(TransactionModel t) => showConfirmDialog(
        context,
        title: AppStrings.deleteTransactionTitle,
        message: AppStrings.deleteTransactionBody,
      );

  Future<void> _delete(TransactionModel t) async {
    final notifier = ref.read(transactionsProvider.notifier);
    await notifier.remove(t.id);
    if (!mounted) return;
    showAppSnackBar(
      context,
      AppStrings.transactionDeleted,
      actionLabel: 'Urungkan',
      onAction: () => notifier.restore(t),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(transactionFilterProvider);
    final filtered = ref.watch(filteredTransactionsProvider);
    final categories = ref.watch(categoryMapProvider);
    final today = ref.watch(clockProvider).today();
    final hasAny = (ref.watch(transactionsProvider).value ?? const []).isNotEmpty;

    // Sinkronkan kolom pencarian bila filter diubah dari halaman lain.
    ref.listen(transactionFilterProvider.select((f) => f.query), (prev, next) {
      if (_search.text != next) _search.text = next;
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.navTransactions),
        actions: [
          if (filter.isActive)
            TextButton(
              onPressed: () {
                _search.clear();
                ref.read(transactionFilterProvider.notifier).reset();
              },
              child: const Text('Reset'),
            ),
          IconButton(
            tooltip: 'Filter kategori & tanggal',
            onPressed: () => showTransactionFilterSheet(context),
            icon: Badge(
              isLabelVisible: filter.advancedCount > 0,
              label: Text('${filter.advancedCount}'),
              child: const Icon(Icons.tune_rounded),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.xs,
              AppSpacing.page,
              AppSpacing.sm,
            ),
            child: Column(
              children: [
                TextField(
                  controller: _search,
                  onChanged: ref.read(transactionFilterProvider.notifier).setQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari catatan, kategori, atau nominal',
                    prefixIcon: const Icon(Icons.search_rounded, semanticLabel: 'Cari'),
                    suffixIcon: filter.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: () {
                              _search.clear();
                              ref
                                  .read(transactionFilterProvider.notifier)
                                  .setQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<TransactionType?>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: null, label: Text('Semua')),
                      ButtonSegment(
                        value: TransactionType.income,
                        label: Text(AppStrings.income),
                      ),
                      ButtonSegment(
                        value: TransactionType.expense,
                        label: Text(AppStrings.expense),
                      ),
                    ],
                    selected: {filter.type},
                    onSelectionChanged: (s) => ref
                        .read(transactionFilterProvider.notifier)
                        .setType(s.first),
                  ),
                ),
                if (filter.advancedCount > 0) ...[
                  const SizedBox(height: AppSpacing.xs),
                  _ActiveFilters(filter: filter),
                ],
              ],
            ),
          ),
          Expanded(
            child: filtered.when(
              skipLoadingOnReload: true,
              loading: () => const LoadingState(),
              error: (e, _) => ErrorState(
                onRetry: () => ref.invalidate(transactionsProvider),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return SingleChildScrollView(
                    child: hasAny
                        ? const EmptyState(
                            icon: Icons.search_off_rounded,
                            title: AppStrings.emptySearchTitle,
                            message: AppStrings.emptySearchBody,
                          )
                        : EmptyState(
                            title: AppStrings.emptyTransactionsTitle,
                            message: AppStrings.emptyTransactionsBody,
                            actionLabel: AppStrings.addTransaction,
                            onAction: () => Navigator.of(context).pushNamed(
                              AppRoutes.addTransaction,
                              arguments: const AddTransactionArgs(),
                            ),
                          ),
                  );
                }
                final groups = groupByDate(list);
                final summary = FinanceCalculator.summarize(list);
                return CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(
                      child: _ResultSummary(
                        count: list.length,
                        income: summary.totalIncome,
                        expense: summary.totalExpense,
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        0,
                        AppSpacing.page,
                        120,
                      ),
                      sliver: SliverList.builder(
                        itemCount: groups.length,
                        itemBuilder: (context, gi) {
                          final g = groups[gi];
                          return FadeSlideIn(
                            index: gi,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _GroupHeader(
                                    label: DateFormatterId.relativeDay(
                                        g.date, today),
                                    net: g.net,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Card(
                                    clipBehavior: Clip.antiAlias,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.all(AppSpacing.xxs),
                                      child: Column(
                                        children: [
                                          for (final t in g.items)
                                            Dismissible(
                                              key: ValueKey(t.id),
                                              direction:
                                                  DismissDirection.endToStart,
                                              confirmDismiss: (_) =>
                                                  _confirmDelete(t),
                                              onDismissed: (_) => _delete(t),
                                              background: const _DeleteBackground(),
                                              child: TransactionItem(
                                                transaction: t,
                                                category:
                                                    categories[t.categoryId],
                                                onTap: () =>
                                                    Navigator.of(context)
                                                        .pushNamed(
                                                  AppRoutes.transactionDetail,
                                                  arguments: t.id,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label, required this.net});

  final String label;
  final int net;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: context.text.labelMedium?.copyWith(
              color: context.palette.textMuted,
            ),
          ),
        ),
        Text(
          CurrencyFormatter.format(net, showSign: true),
          style: context.text.labelMedium?.copyWith(
            color: net >= 0 ? context.palette.successText : context.palette.danger,
            fontFeatures: AppTextStyles.tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _ResultSummary extends StatelessWidget {
  const _ResultSummary({
    required this.count,
    required this.income,
    required this.expense,
  });

  final int count;
  final int income;
  final int expense;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: context.palette.brandSoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$count transaksi',
                style: context.text.labelMedium,
              ),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  '+${CurrencyFormatter.format(income)}  '
                  '-${CurrencyFormatter.format(expense)}',
                  style: context.text.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppTextStyles.tabularFigures,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveFilters extends ConsumerWidget {
  const _ActiveFilters({required this.filter});

  final TransactionFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(transactionFilterProvider.notifier);
    final categories = ref.watch(categoryMapProvider);
    final names = filter.categoryIds
        .map((id) => categories[id]?.name)
        .whereType<String>()
        .toList();
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          if (filter.categoryIds.isNotEmpty)
            InputChip(
              label: Text(
                names.length == 1 ? names.first : '${names.length} kategori',
              ),
              avatar: const Icon(Icons.category_outlined, size: 16),
              onDeleted: () => notifier.setCategories(const {}),
              deleteButtonTooltipMessage: 'Hapus filter kategori',
              onPressed: () => showTransactionFilterSheet(context),
            ),
          if (filter.hasDateRange)
            InputChip(
              label: Text(
                DateFormatterId.range(filter.start!, filter.endInclusive!),
              ),
              avatar: const Icon(Icons.date_range_outlined, size: 16),
              onDeleted: () => notifier.setDateRange(null, null),
              deleteButtonTooltipMessage: 'Hapus filter tanggal',
              onPressed: () => showTransactionFilterSheet(context),
            ),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.lg),
      color: context.palette.dangerSoft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.delete,
            style: context.text.labelLarge?.copyWith(
              color: context.palette.danger,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(Icons.delete_outline_rounded, color: context.palette.danger),
        ],
      ),
    );
  }
}
