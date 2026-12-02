import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/date_utils.dart';
import '../core/utils/id_generator.dart';
import '../models/budget_model.dart';
import '../services/finance_calculator.dart';
import 'auth_provider.dart';
import 'core_providers.dart';
import 'settings_provider.dart';
import 'transaction_provider.dart';

/// Bulan yang sedang dilihat di halaman Anggaran (tanggal 1 bulan tsb).
final selectedBudgetMonthProvider =
    NotifierProvider<SelectedBudgetMonth, DateTime>(SelectedBudgetMonth.new);

class SelectedBudgetMonth extends Notifier<DateTime> {
  @override
  DateTime build() => DateUtilsId.startOfMonth(ref.watch(clockProvider).now());

  void previous() => state = DateUtilsId.addMonths(state, -1);
  void next() => state = DateUtilsId.addMonths(state, 1);
  void set(DateTime month) => state = DateUtilsId.startOfMonth(month);
}

/// Anggaran pada bulan terpilih.
final budgetsProvider =
    AsyncNotifierProvider<BudgetsNotifier, List<BudgetModel>>(
  BudgetsNotifier.new,
);

class BudgetsNotifier extends AsyncNotifier<List<BudgetModel>> {
  @override
  Future<List<BudgetModel>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    final month = ref.watch(selectedBudgetMonthProvider);
    if (userId == null) return const [];
    return ref
        .watch(budgetRepositoryProvider)
        .getForMonth(userId, month.year, month.month);
  }

  Future<void> _reload() async {
    final userId = ref.read(currentUserIdProvider);
    final month = ref.read(selectedBudgetMonthProvider);
    if (userId == null) {
      state = const AsyncData([]);
      return;
    }
    state = AsyncData(await ref
        .read(budgetRepositoryProvider)
        .getForMonth(userId, month.year, month.month));
  }

  /// Menyimpan anggaran untuk [categoryId] (atau [BudgetModel.totalKey]
  /// untuk total anggaran bulanan) pada bulan terpilih.
  Future<void> setBudget(String categoryId, int amount) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final month = ref.read(selectedBudgetMonthProvider);
    final existing = (state.value ?? const <BudgetModel>[])
        .where((b) => b.categoryId == categoryId)
        .firstOrNull;
    await ref.read(budgetRepositoryProvider).upsert(BudgetModel(
          id: existing?.id ?? IdGenerator.generate('bdg_'),
          userId: userId,
          year: month.year,
          month: month.month,
          categoryId: categoryId,
          amount: amount,
        ));
    await _reload();
  }

  Future<void> removeBudget(String id) async {
    await ref.read(budgetRepositoryProvider).delete(id);
    await _reload();
  }

  /// Menyalin anggaran bulan sebelumnya ke bulan terpilih.
  /// Mengembalikan jumlah anggaran yang disalin.
  Future<int> copyFromPreviousMonth() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return 0;
    final month = ref.read(selectedBudgetMonthProvider);
    final prev = DateUtilsId.addMonths(month, -1);
    final repo = ref.read(budgetRepositoryProvider);
    final previous = await repo.getForMonth(userId, prev.year, prev.month);
    for (final b in previous) {
      await repo.upsert(BudgetModel(
        id: IdGenerator.generate('bdg_'),
        userId: userId,
        year: month.year,
        month: month.month,
        categoryId: b.categoryId,
        amount: b.amount,
      ));
    }
    await _reload();
    return previous.length;
  }
}

/// Ringkasan penggunaan anggaran bulan terpilih, dihitung dari transaksi.
final budgetOverviewProvider = Provider<AsyncValue<BudgetOverview>>((ref) {
  final budgets = ref.watch(budgetsProvider);
  final transactions = ref.watch(transactionsProvider);
  final month = ref.watch(selectedBudgetMonthProvider);
  final threshold =
      ref.watch(settingsProvider.select((s) => s.budgetAlertThreshold));

  if (budgets.hasError) {
    return AsyncError(budgets.error!, budgets.stackTrace ?? StackTrace.current);
  }
  if (transactions.hasError) {
    return AsyncError(
        transactions.error!, transactions.stackTrace ?? StackTrace.current);
  }
  final b = budgets.value;
  final t = transactions.value;
  if (b == null || t == null) return const AsyncLoading();

  return AsyncData(FinanceCalculator.budgetOverview(
    budgets: b,
    monthTransactions: FinanceCalculator.inMonth(t, month),
    thresholdPercent: threshold,
  ));
});

/// Ringkasan anggaran bulan **berjalan** untuk banner di Beranda, tidak
/// terpengaruh bulan yang sedang dilihat di halaman Anggaran.
final currentMonthBudgetAlertProvider = FutureProvider<BudgetOverview?>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  final now = ref.watch(clockProvider).now();
  // Ikut diperbarui saat anggaran diubah.
  ref.watch(budgetsProvider);
  final threshold =
      ref.watch(settingsProvider.select((s) => s.budgetAlertThreshold));
  final transactions = await ref.watch(transactionsProvider.future);
  final budgets = await ref
      .read(budgetRepositoryProvider)
      .getForMonth(userId, now.year, now.month);
  if (budgets.isEmpty) return null;
  return FinanceCalculator.budgetOverview(
    budgets: budgets,
    monthTransactions: FinanceCalculator.inMonth(transactions, now),
    thresholdPercent: threshold,
  );
});
