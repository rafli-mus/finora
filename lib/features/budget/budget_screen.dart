import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../models/budget_model.dart';
import '../../models/category_model.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/core_providers.dart';
import '../../providers/transaction_provider.dart';
import '../../services/finance_calculator.dart';
import '../../widgets/animated_progress_bar.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/budget_progress_card.dart';
import '../../widgets/feedback.dart';
import '../../widgets/period_switcher.dart';
import '../../widgets/section_header.dart';
import '../../widgets/states.dart';
import 'widgets/budget_editor_sheet.dart';

/// Halaman Anggaran: total anggaran bulanan & anggaran per kategori.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  Future<void> _editTotal(BuildContext context, WidgetRef ref, BudgetModel? current) async {
    final result = await showBudgetAmountSheet(
      context,
      title: AppStrings.monthlyBudget,
      subtitle: 'Batas total pengeluaran untuk bulan ini.',
      initialAmount: current?.amount,
      canDelete: current != null,
    );
    if (result == null) return;
    final notifier = ref.read(budgetsProvider.notifier);
    if (result.delete && current != null) {
      await notifier.removeBudget(current.id);
    } else if (result.amount != null) {
      await notifier.setBudget(BudgetModel.totalKey, result.amount!);
    }
    if (context.mounted) showAppSnackBar(context, 'Anggaran bulanan disimpan');
  }

  Future<void> _editCategory(
    BuildContext context,
    WidgetRef ref,
    CategoryBudgetUsage item,
    CategoryModel? category,
  ) async {
    final result = await showBudgetAmountSheet(
      context,
      title: 'Anggaran ${category?.name ?? 'kategori'}',
      subtitle:
          'Terpakai ${CurrencyFormatter.format(item.usage.spent)} bulan ini.',
      initialAmount: item.budget.amount,
      canDelete: true,
    );
    if (result == null) return;
    final notifier = ref.read(budgetsProvider.notifier);
    if (result.delete) {
      await notifier.removeBudget(item.budget.id);
      if (context.mounted) showAppSnackBar(context, 'Anggaran kategori dihapus');
    } else if (result.amount != null) {
      await notifier.setBudget(item.budget.categoryId, result.amount!);
      if (context.mounted) showAppSnackBar(context, 'Anggaran kategori diperbarui');
    }
  }

  Future<void> _addCategory(BuildContext context, WidgetRef ref, Set<String> used) async {
    final result = await showAddCategoryBudgetSheet(context, excludedIds: used);
    if (result == null) return;
    await ref.read(budgetsProvider.notifier).setBudget(result.categoryId, result.amount);
    if (context.mounted) showAppSnackBar(context, 'Anggaran kategori ditambahkan');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedBudgetMonthProvider);
    final today = ref.watch(clockProvider).today();
    final overview = ref.watch(budgetOverviewProvider);
    final budgets = ref.watch(budgetsProvider).value ?? const <BudgetModel>[];
    final categories = ref.watch(categoryMapProvider);
    final monthNotifier = ref.read(selectedBudgetMonthProvider.notifier);
    final isCurrentMonth =
        month.year == today.year && month.month == today.month;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.navBudget)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(budgetsProvider);
          ref.invalidate(transactionsProvider);
          await ref.read(budgetsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.xs,
            AppSpacing.page,
            120,
          ),
          children: [
            PeriodSwitcher(
              label: DateFormatterId.monthYear(month),
              onPrevious: monthNotifier.previous,
              onNext: monthNotifier.next,
              onTapLabel: isCurrentMonth ? null : () => monthNotifier.set(today),
            ),
            const SizedBox(height: AppSpacing.md),
            ...overview.when<List<Widget>>(
              skipLoadingOnReload: true,
              loading: () => const [LoadingState(itemCount: 4)],
              error: (e, _) => [
                ErrorState(onRetry: () => ref.invalidate(budgetsProvider)),
              ],
              data: (o) {
                final used = o.categories.map((c) => c.budget.categoryId).toSet();
                return [
                  FadeSlideIn(
                    child: _TotalBudgetCard(
                      overview: o,
                      month: month,
                      today: today,
                      onEdit: () => _editTotal(context, ref, o.totalBudget),
                    ),
                  ),
                  if (budgets.isEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final count = await ref
                            .read(budgetsProvider.notifier)
                            .copyFromPreviousMonth();
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          count == 0
                              ? 'Bulan lalu belum punya anggaran untuk disalin'
                              : '$count anggaran disalin dari bulan lalu',
                          type: count == 0 ? FeedbackType.info : FeedbackType.success,
                        );
                      },
                      icon: const Icon(Icons.content_copy_rounded, size: 18),
                      label: const Text('Salin anggaran bulan lalu'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: AppStrings.categoryBudget,
                    subtitle: 'Batasi pengeluaran per kategori',
                    actionLabel: 'Tambah',
                    onAction: () => _addCategory(context, ref, used),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (o.categories.isEmpty)
                    Card(
                      child: EmptyState(
                        compact: true,
                        icon: Icons.pie_chart_outline_rounded,
                        title: AppStrings.emptyBudgetTitle,
                        message: AppStrings.emptyBudgetBody,
                        actionLabel: 'Tambah Anggaran',
                        onAction: () => _addCategory(context, ref, used),
                      ),
                    )
                  else
                    for (var i = 0; i < o.categories.length; i++) ...[
                      FadeSlideIn(
                        index: i,
                        child: BudgetProgressCard(
                          category: categories[o.categories[i].budget.categoryId],
                          usage: o.categories[i].usage,
                          onTap: () => _editCategory(
                            context,
                            ref,
                            o.categories[i],
                            categories[o.categories[i].budget.categoryId],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  _UnbudgetedInfo(overview: o, categories: categories),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalBudgetCard extends StatelessWidget {
  const _TotalBudgetCard({
    required this.overview,
    required this.month,
    required this.today,
    required this.onEdit,
  });

  final BudgetOverview overview;
  final DateTime month;
  final DateTime today;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final usage = overview.totalUsage;
    final palette = context.palette;

    if (usage == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.monthlyBudget, style: context.text.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Belum ada anggaran bulanan. Pengeluaran bulan ini: '
                '${CurrencyFormatter.format(overview.spentTotal)}.',
                style: context.text.bodyMedium?.copyWith(color: palette.textMuted),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Atur Anggaran Bulanan'),
              ),
            ],
          ),
        ),
      );
    }

    final color = usage.status.color(context);
    final isCurrent = month.year == today.year && month.month == today.month;
    final daysInMonth = DateUtilsId.daysInMonth(month.year, month.month);
    final daysLeft = isCurrent ? daysInMonth - today.day + 1 : 0;
    final perDay =
        daysLeft > 0 && usage.remaining > 0 ? usage.remaining ~/ daysLeft : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(AppStrings.remainingBudget,
                      style: context.text.bodyMedium?.copyWith(
                        color: palette.textMuted,
                      )),
                ),
                IconButton(
                  tooltip: 'Ubah anggaran bulanan',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                CurrencyFormatter.format(usage.remaining),
                style: context.text.displaySmall?.copyWith(
                  color: usage.remaining < 0 ? palette.danger : null,
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              '${AppStrings.used} ${CurrencyFormatter.format(usage.spent)} dari '
              '${CurrencyFormatter.format(usage.limit)}',
              style: context.text.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AnimatedProgressBar(
              value: usage.ratio,
              color: color,
              trackColor: usage.status.softColor(context),
              height: 10,
              semanticLabel: 'Pemakaian anggaran bulanan',
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                BudgetStatusBadge(status: usage.status),
                const Spacer(),
                Text(
                  '${usage.percent}% terpakai',
                  style: context.text.labelMedium?.copyWith(color: color),
                ),
              ],
            ),
            if (isCurrent && usage.remaining > 0) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: palette.brandSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  'Batas aman: ${CurrencyFormatter.format(perDay)}/hari '
                  'untuk $daysLeft hari tersisa.',
                  style: context.text.bodyMedium,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UnbudgetedInfo extends StatelessWidget {
  const _UnbudgetedInfo({required this.overview, required this.categories});

  final BudgetOverview overview;
  final Map<String, CategoryModel> categories;

  @override
  Widget build(BuildContext context) {
    final budgeted = overview.categories.map((c) => c.budget.categoryId).toSet();
    final unbudgeted = overview.spentByCategory.entries
        .where((e) => !budgeted.contains(e.key))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (unbudgeted.isEmpty) return const SizedBox.shrink();
    final total = unbudgeted.fold<int>(0, (s, e) => s + e.value);
    final top = unbudgeted
        .take(3)
        .map((e) => categories[e.key]?.name)
        .whereType<String>()
        .join(', ');
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded,
              size: 18, color: context.palette.textMuted),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Pengeluaran tanpa anggaran: ${CurrencyFormatter.format(total)}'
              '${top.isEmpty ? '' : ' ($top)'}.',
              style: context.text.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
