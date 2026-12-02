import '../core/utils/date_formatter.dart';
import '../core/utils/date_utils.dart';
import '../models/budget_model.dart';
import '../models/finance_summary.dart';
import '../models/transaction_model.dart';
import '../models/transaction_type.dart';

/// Kumpulan perhitungan keuangan murni (tanpa UI & database) sehingga mudah
/// diuji dan dipakai ulang oleh Beranda, Anggaran, dan Statistik.
abstract final class FinanceCalculator {
  /// Total pemasukan, pengeluaran, dan saldo.
  static FinanceSummary summarize(Iterable<TransactionModel> transactions) {
    var income = 0;
    var expense = 0;
    for (final t in transactions) {
      if (t.isIncome) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return FinanceSummary(totalIncome: income, totalExpense: expense);
  }

  /// Transaksi dalam rentang [start, end).
  static List<TransactionModel> inRange(
    Iterable<TransactionModel> transactions,
    DateTime start,
    DateTime end,
  ) =>
      transactions
          .where((t) => DateUtilsId.inRange(t.date, start, end))
          .toList();

  /// Transaksi pada bulan yang memuat [month].
  static List<TransactionModel> inMonth(
    Iterable<TransactionModel> transactions,
    DateTime month,
  ) =>
      inRange(
        transactions,
        DateUtilsId.startOfMonth(month),
        DateUtilsId.startOfNextMonth(month),
      );

  /// Arus kas per bulan untuk [count] bulan terakhir hingga bulan [now].
  static List<ChartBucket> monthlySeries(
    Iterable<TransactionModel> transactions,
    DateTime now, {
    int count = 6,
  }) {
    final list = transactions.toList();
    final buckets = <ChartBucket>[];
    for (var i = count - 1; i >= 0; i--) {
      final start = DateUtilsId.addMonths(now, -i);
      final end = DateUtilsId.startOfNextMonth(start);
      final s = summarize(inRange(list, start, end));
      buckets.add(ChartBucket(
        label: DateFormatterId.shortMonthName(start.month),
        start: start,
        end: end,
        income: s.totalIncome,
        expense: s.totalExpense,
      ));
    }
    return buckets;
  }

  /// Total per kategori untuk [type], diurutkan dari yang terbesar.
  static List<CategoryTotal> totalsByCategory(
    Iterable<TransactionModel> transactions, {
    TransactionType type = TransactionType.expense,
  }) {
    final amounts = <String, int>{};
    final counts = <String, int>{};
    var total = 0;
    for (final t in transactions) {
      if (t.type != type) continue;
      amounts[t.categoryId] = (amounts[t.categoryId] ?? 0) + t.amount;
      counts[t.categoryId] = (counts[t.categoryId] ?? 0) + 1;
      total += t.amount;
    }
    final result = amounts.entries
        .map((e) => CategoryTotal(
              categoryId: e.key,
              amount: e.value,
              share: total == 0 ? 0 : e.value / total,
              count: counts[e.key] ?? 0,
            ))
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return result;
  }

  /// Status anggaran berdasarkan [thresholdPercent] (contoh 80).
  static BudgetUsage budgetUsage({
    required int limit,
    required int spent,
    int thresholdPercent = 80,
  }) {
    final BudgetStatus status;
    if (limit > 0 && spent > limit) {
      status = BudgetStatus.over;
    } else if (limit > 0 && spent * 100 >= limit * thresholdPercent) {
      status = BudgetStatus.warning;
    } else if (limit <= 0 && spent > 0) {
      status = BudgetStatus.over;
    } else {
      status = BudgetStatus.safe;
    }
    return BudgetUsage(limit: limit, spent: spent, status: status);
  }

  /// Ringkasan anggaran satu bulan: total & per kategori.
  static BudgetOverview budgetOverview({
    required List<BudgetModel> budgets,
    required Iterable<TransactionModel> monthTransactions,
    int thresholdPercent = 80,
  }) {
    final expenses = monthTransactions.where((t) => t.isExpense).toList();
    final spentTotal = expenses.fold<int>(0, (sum, t) => sum + t.amount);
    final spentByCategory = <String, int>{};
    for (final t in expenses) {
      spentByCategory[t.categoryId] =
          (spentByCategory[t.categoryId] ?? 0) + t.amount;
    }

    BudgetModel? total;
    final categoryBudgets = <BudgetModel>[];
    for (final b in budgets) {
      if (b.isTotal) {
        total = b;
      } else {
        categoryBudgets.add(b);
      }
    }

    final items = categoryBudgets
        .map((b) => CategoryBudgetUsage(
              budget: b,
              usage: budgetUsage(
                limit: b.amount,
                spent: spentByCategory[b.categoryId] ?? 0,
                thresholdPercent: thresholdPercent,
              ),
            ))
        .toList()
      ..sort((a, b) => b.usage.ratio.compareTo(a.usage.ratio));

    return BudgetOverview(
      totalBudget: total,
      totalUsage: total == null
          ? null
          : budgetUsage(
              limit: total.amount,
              spent: spentTotal,
              thresholdPercent: thresholdPercent,
            ),
      spentTotal: spentTotal,
      categories: items,
      spentByCategory: spentByCategory,
    );
  }
}

/// Penggunaan anggaran per kategori.
class CategoryBudgetUsage {
  const CategoryBudgetUsage({required this.budget, required this.usage});

  final BudgetModel budget;
  final BudgetUsage usage;
}

/// Ringkasan seluruh anggaran pada satu bulan.
class BudgetOverview {
  const BudgetOverview({
    required this.totalBudget,
    required this.totalUsage,
    required this.spentTotal,
    required this.categories,
    required this.spentByCategory,
  });

  final BudgetModel? totalBudget;
  final BudgetUsage? totalUsage;
  final int spentTotal;
  final List<CategoryBudgetUsage> categories;
  final Map<String, int> spentByCategory;

  /// Jumlah kategori yang hampir habis atau terlampaui.
  int get alertCount =>
      categories.where((c) => c.usage.status != BudgetStatus.safe).length +
      (totalUsage != null && totalUsage!.status != BudgetStatus.safe ? 1 : 0);
}
