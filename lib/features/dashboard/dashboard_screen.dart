import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_type.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/core_providers.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/charts/cashflow_bar_chart.dart';
import '../../widgets/section_header.dart';
import '../../widgets/states.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/transaction_item.dart';
import '../../widgets/user_avatar.dart';
import '../transactions/add_transaction_screen.dart';
import 'widgets/budget_alert_banner.dart';
import 'widgets/quick_actions.dart';
import 'widgets/tip_card.dart';

/// Beranda: ringkasan saldo, arus kas, dan transaksi terbaru.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _openAdd(BuildContext context, TransactionType type) {
    Navigator.of(context).pushNamed(
      AppRoutes.addTransaction,
      arguments: AddTransactionArgs(initialType: type),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final now = ref.watch(clockProvider).now();
    final data = ref.watch(dashboardProvider);
    final settings = ref.watch(settingsProvider);
    final categories = ref.watch(categoryMapProvider);
    final alert = ref.watch(currentMonthBudgetAlertProvider).value;
    final hidden = settings.hideBalance;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(transactionsProvider);
            ref.invalidate(budgetsProvider);
            await ref.read(transactionsProvider.future);
          },
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => ref
                            .read(mainTabProvider.notifier)
                            .select(MainTabNotifier.profile),
                        child: UserAvatar(user: user, size: 46),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${DateFormatterId.greeting(now)},',
                              style: context.text.bodySmall,
                            ),
                            Text(
                              user?.firstName ?? 'Kamu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleLarge,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: AppStrings.statistics,
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.statistics),
                        icon: const Icon(Icons.insights_rounded),
                      ),
                    ],
                  ),
                ),
              ),
              ...data.when<List<Widget>>(
                skipLoadingOnReload: true,
                loading: () => [
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: LoadingState(),
                  ),
                ],
                error: (e, _) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(
                      onRetry: () => ref.invalidate(transactionsProvider),
                    ),
                  ),
                ],
                data: (d) => [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.lg,
                      AppSpacing.page,
                      120,
                    ),
                    sliver: SliverList.list(
                      children: [
                        FadeSlideIn(
                          child: BalanceCard(
                            balance: d.overall.balance,
                            monthNet: d.thisMonth.balance,
                            savingRate: d.thisMonth.savingRate,
                            hidden: hidden,
                            caption: 'Per ${DateFormatterId.fullDate(now)}',
                            onToggleHidden: () => ref
                                .read(settingsProvider.notifier)
                                .setHideBalance(!hidden),
                          ),
                        ),
                        if (settings.notificationsEnabled &&
                            alert != null &&
                            alert.alertCount > 0) ...[
                          const SizedBox(height: AppSpacing.md),
                          FadeSlideIn(
                            index: 1,
                            child: BudgetAlertBanner(
                              overview: alert,
                              categories: categories,
                              onTap: () => ref
                                  .read(mainTabProvider.notifier)
                                  .select(MainTabNotifier.budget),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        FadeSlideIn(
                          index: 1,
                          child: Row(
                            children: [
                              Expanded(
                                child: IncomeCard(
                                  amount: d.thisMonth.totalIncome,
                                  caption: DateFormatterId.monthYear(now),
                                  hidden: hidden,
                                  onTap: () => Navigator.of(context)
                                      .pushNamed(AppRoutes.statistics),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: ExpenseCard(
                                  amount: d.thisMonth.totalExpense,
                                  caption: DateFormatterId.monthYear(now),
                                  hidden: hidden,
                                  onTap: () => Navigator.of(context)
                                      .pushNamed(AppRoutes.statistics),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FadeSlideIn(
                          index: 2,
                          child: QuickActions(
                            onAddIncome: () =>
                                _openAdd(context, TransactionType.income),
                            onAddExpense: () =>
                                _openAdd(context, TransactionType.expense),
                            onStatistics: () => Navigator.of(context)
                                .pushNamed(AppRoutes.statistics),
                            onBudget: () => ref
                                .read(mainTabProvider.notifier)
                                .select(MainTabNotifier.budget),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FadeSlideIn(
                          index: 3,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SectionHeader(
                                    title: AppStrings.monthlyOverview,
                                    subtitle: 'Ketuk batang untuk detail',
                                    actionLabel: 'Statistik',
                                    onAction: () => Navigator.of(context)
                                        .pushNamed(AppRoutes.statistics),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  CashflowBarChart(
                                    buckets: d.monthlySeries,
                                    height: 170,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (user != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          FadeSlideIn(
                            index: 4,
                            child: TipCard(
                              occupation: user.occupation,
                              dayOfYear: now.difference(DateTime(now.year)).inDays,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        SectionHeader(
                          title: AppStrings.recentTransactions,
                          actionLabel:
                              d.hasTransactions ? AppStrings.seeAll : null,
                          onAction: () => ref
                              .read(mainTabProvider.notifier)
                              .select(MainTabNotifier.transactions),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        if (!d.hasTransactions)
                          Card(
                            child: EmptyState(
                              compact: true,
                              title: AppStrings.emptyTransactionsTitle,
                              message: AppStrings.emptyTransactionsBody,
                              actionLabel: AppStrings.addTransaction,
                              onAction: () =>
                                  _openAdd(context, TransactionType.expense),
                            ),
                          )
                        else
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xs),
                              child: Column(
                                children: [
                                  for (var i = 0; i < d.recent.length; i++)
                                    FadeSlideIn(
                                      index: i,
                                      child: TransactionItem(
                                        transaction: d.recent[i],
                                        category:
                                            categories[d.recent[i].categoryId],
                                        showDate: true,
                                        onTap: () => Navigator.of(context)
                                            .pushNamed(
                                          AppRoutes.transactionDetail,
                                          arguments: d.recent[i].id,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        if (d.hasTransactions) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Saldo dihitung dari seluruh transaksi: '
                            '${CurrencyFormatter.format(d.overall.totalIncome)} '
                            'pemasukan − '
                            '${CurrencyFormatter.format(d.overall.totalExpense)} '
                            'pengeluaran.',
                            textAlign: TextAlign.center,
                            style: context.text.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
