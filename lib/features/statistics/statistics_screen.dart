import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/category_model.dart';
import '../../models/finance_summary.dart';
import '../../providers/category_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../providers/transaction_filter_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/statistics_service.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/category_avatar.dart';
import '../../widgets/charts/cashflow_bar_chart.dart';
import '../../widgets/charts/donut_chart.dart';
import '../../widgets/period_switcher.dart';
import '../../widgets/section_header.dart';
import '../../widgets/states.dart';
import '../../widgets/summary_card.dart';

/// Statistik pemasukan & pengeluaran dengan filter mingguan/bulanan/tahunan.
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  void _openCategory(BuildContext context, WidgetRef ref, String categoryId) {
    ref.read(transactionFilterProvider.notifier).showCategory(categoryId);
    ref.read(mainTabProvider.notifier).select(MainTabNotifier.transactions);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(statsPeriodProvider);
    final notifier = ref.read(statsPeriodProvider.notifier);
    final stats = ref.watch(statisticsProvider);
    final categories = ref.watch(categoryMapProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.statistics)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<StatsPeriodType>(
              showSelectedIcon: false,
              segments: [
                for (final t in StatsPeriodType.values)
                  ButtonSegment(value: t, label: Text(t.label)),
              ],
              selected: {period.type},
              onSelectionChanged: (s) => notifier.setType(s.first),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          PeriodSwitcher(
            label: period.label,
            onPrevious: notifier.previous,
            onNext: notifier.canGoNext ? notifier.next : null,
          ),
          const SizedBox(height: AppSpacing.md),
          ...stats.when<List<Widget>>(
            skipLoadingOnReload: true,
            loading: () => const [LoadingState(itemCount: 4)],
            error: (e, _) => [
              ErrorState(onRetry: () => ref.invalidate(transactionsProvider)),
            ],
            data: (r) => _content(context, ref, r, categories),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    StatisticsResult r,
    Map<String, CategoryModel> categories,
  ) {
    final s = r.summary;
    final top = r.topExpenseCategory;
    final topCategory = top == null ? null : categories[top.categoryId];

    return [
      FadeSlideIn(
        child: Row(
          children: [
            Expanded(child: IncomeCard(amount: s.totalIncome)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: ExpenseCard(amount: s.totalExpense)),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      FadeSlideIn(index: 1, child: _NetBalanceCard(summary: s)),
      const SizedBox(height: AppSpacing.md),
      if (r.isEmpty)
        const Card(
          child: EmptyState(
            compact: true,
            icon: Icons.insights_rounded,
            title: AppStrings.emptyStatsTitle,
            message: AppStrings.emptyStatsBody,
          ),
        )
      else ...[
        FadeSlideIn(
          index: 2,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Pemasukan vs Pengeluaran',
                    subtitle: 'Ketuk batang untuk melihat detail',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  CashflowBarChart(
                    key: ValueKey(r.period),
                    buckets: r.buckets,
                    height: 190,
                    highlightLast: false,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FadeSlideIn(
          index: 3,
          child: _InsightCard(
            topName: topCategory?.name,
            topShare: top?.share,
            topAmount: top?.amount,
            averageDaily: r.averageDailyExpense,
            count: r.transactionCount,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FadeSlideIn(
          index: 4,
          child: _CategoryBreakdown(
            totals: r.expenseByCategory,
            totalExpense: s.totalExpense,
            categories: categories,
            onTap: (id) => _openCategory(context, ref, id),
          ),
        ),
      ],
    ];
  }
}

class _NetBalanceCard extends StatelessWidget {
  const _NetBalanceCard({required this.summary});

  final FinanceSummary summary;

  @override
  Widget build(BuildContext context) {
    final net = summary.balance;
    final positive = net >= 0;
    final palette = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: positive ? palette.successSoft : palette.dangerSoft,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(
                positive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                color: positive ? palette.success : palette.danger,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saldo bersih periode ini', style: context.text.bodySmall),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      CurrencyFormatter.format(net, showSign: true),
                      style: context.text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: positive ? palette.successText : palette.danger,
                        fontFeatures: AppTextStyles.tabularFigures,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (summary.totalIncome > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Ditabung', style: context.text.bodySmall),
                  Text(
                    '${(summary.savingRate * 100).round()}%',
                    style: context.text.titleMedium,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.topName,
    required this.topShare,
    required this.topAmount,
    required this.averageDaily,
    required this.count,
  });

  final String? topName;
  final double? topShare;
  final int? topAmount;
  final int averageDaily;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Ringkasan'),
            const SizedBox(height: AppSpacing.sm),
            _InsightRow(
              icon: Icons.local_fire_department_outlined,
              label: 'Pengeluaran terbesar',
              value: topName == null
                  ? 'Belum ada'
                  : '$topName · ${((topShare ?? 0) * 100).round()}%',
              detail: topAmount == null ? null : CurrencyFormatter.format(topAmount!),
            ),
            _InsightRow(
              icon: Icons.calendar_view_day_outlined,
              label: 'Rata-rata pengeluaran harian',
              value: CurrencyFormatter.format(averageDaily),
            ),
            _InsightRow(
              icon: Icons.receipt_long_outlined,
              label: 'Jumlah transaksi',
              value: '$count transaksi',
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.palette.brandSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 18, color: context.colors.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.bodySmall),
                Text(value, style: context.text.titleSmall),
              ],
            ),
          ),
          if (detail != null)
            Text(detail!, style: context.text.labelMedium),
        ],
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({
    required this.totals,
    required this.totalExpense,
    required this.categories,
    required this.onTap,
  });

  final List<CategoryTotal> totals;
  final int totalExpense;
  final Map<String, CategoryModel> categories;
  final ValueChanged<String> onTap;

  static const int _maxSlices = 5;

  @override
  Widget build(BuildContext context) {
    if (totals.isEmpty) {
      return const Card(
        child: EmptyState(
          compact: true,
          icon: Icons.donut_large_rounded,
          title: 'Belum ada pengeluaran',
          message: 'Grafik kategori akan muncul setelah ada pengeluaran.',
        ),
      );
    }
    final shown = totals.take(_maxSlices).toList();
    final rest = totals.skip(_maxSlices).fold<int>(0, (s, t) => s + t.amount);
    final slices = [
      for (final t in shown)
        DonutSlice(
          value: t.amount,
          color: Color(categories[t.categoryId]?.colorValue ?? 0xFF64748B),
          label: categories[t.categoryId]?.name ?? 'Lainnya',
        ),
      if (rest > 0)
        DonutSlice(
          value: rest,
          color: context.palette.textMuted,
          label: 'Kategori lain',
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Pengeluaran per Kategori',
              subtitle: 'Ketuk kategori untuk melihat transaksinya',
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: DonutChart(
                slices: slices,
                size: 190,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Total', style: context.text.bodySmall),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          CurrencyFormatter.compact(totalExpense),
                          style: context.text.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final t in totals)
              InkWell(
                onTap: () => onTap(t.categoryId),
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.xs,
                    horizontal: AppSpacing.xxs,
                  ),
                  child: Row(
                    children: [
                      CategoryAvatar(category: categories[t.categoryId], size: 36),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              categories[t.categoryId]?.name ?? 'Lainnya',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall,
                            ),
                            Text(
                              '${t.count} transaksi · ${(t.share * 100).toStringAsFixed(1).replaceAll('.', ',')}%',
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(t.amount),
                        style: context.text.titleSmall?.copyWith(
                          fontFeatures: AppTextStyles.tabularFigures,
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded,
                          color: context.palette.textMuted),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
