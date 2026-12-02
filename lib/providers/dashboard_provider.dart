import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/finance_summary.dart';
import '../models/transaction_model.dart';
import '../services/finance_calculator.dart';
import 'core_providers.dart';
import 'transaction_provider.dart';

/// Data yang ditampilkan di Beranda.
class DashboardData {
  const DashboardData({
    required this.overall,
    required this.thisMonth,
    required this.monthlySeries,
    required this.recent,
    required this.hasTransactions,
  });

  /// Saldo keseluruhan (semua transaksi).
  final FinanceSummary overall;

  /// Pemasukan & pengeluaran bulan berjalan.
  final FinanceSummary thisMonth;
  final List<ChartBucket> monthlySeries;
  final List<TransactionModel> recent;
  final bool hasTransactions;
}

final dashboardProvider = Provider<AsyncValue<DashboardData>>((ref) {
  final now = ref.watch(clockProvider).now();
  return ref.watch(transactionsProvider).whenData((list) {
    return DashboardData(
      overall: FinanceCalculator.summarize(list),
      thisMonth: FinanceCalculator.summarize(
        FinanceCalculator.inMonth(list, now),
      ),
      monthlySeries: FinanceCalculator.monthlySeries(list, now),
      recent: list.take(5).toList(),
      hasTransactions: list.isNotEmpty,
    );
  });
});
