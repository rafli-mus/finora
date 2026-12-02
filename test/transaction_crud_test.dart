import 'package:finora/models/budget_model.dart';
import 'package:finora/models/payment_method.dart';
import 'package:finora/models/transaction_type.dart';
import 'package:finora/providers/budget_provider.dart';
import 'package:finora/providers/dashboard_provider.dart';
import 'package:finora/providers/statistics_provider.dart';
import 'package:finora/providers/transaction_filter_provider.dart';
import 'package:finora/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  late TestEnv env;

  setUp(() => env = TestEnv());
  tearDown(() => env.dispose());

  Future<void> addSample() async {
    final n = env.container.read(transactionsProvider.notifier);
    await env.container.read(transactionsProvider.future);
    await n.add(
      type: TransactionType.income,
      amount: 1500000,
      categoryId: 'inc_uang_saku',
      paymentMethod: PaymentMethod.bankTransfer,
      date: DateTime(2026, 11, 1),
      note: 'Uang saku bulanan',
    );
    await n.add(
      type: TransactionType.expense,
      amount: 15000,
      categoryId: 'exp_makanan',
      paymentMethod: PaymentMethod.cash,
      date: DateTime(2026, 11, 13),
      note: 'Makan di warung',
    );
  }

  test('Penambahan transaksi tersimpan & memperbarui dashboard', () async {
    await addSample();
    final list = env.container.read(transactionsProvider).value!;
    expect(list.length, 2);
    expect(env.transactions.items.length, 2);
    // Terbaru lebih dulu
    expect(list.first.note, 'Makan di warung');

    final dash = env.container.read(dashboardProvider).value!;
    expect(dash.overall.balance, 1485000);
    expect(dash.thisMonth.totalIncome, 1500000);
    expect(dash.thisMonth.totalExpense, 15000);
    expect(dash.recent.length, 2);
  });

  test('Pengeditan transaksi', () async {
    await addSample();
    final n = env.container.read(transactionsProvider.notifier);
    final original = env.container
        .read(transactionsProvider)
        .value!
        .firstWhere((t) => t.isExpense);

    await n.edit(original.copyWith(
      amount: 25000,
      categoryId: 'exp_transportasi',
      note: '  Bensin motor  ',
    ));

    final updated = env.transactions.items[original.id]!;
    expect(updated.amount, 25000);
    expect(updated.categoryId, 'exp_transportasi');
    expect(updated.note, 'Bensin motor');
    expect(updated.createdAt, original.createdAt);

    final dash = env.container.read(dashboardProvider).value!;
    expect(dash.overall.balance, 1475000);
  });

  test('Penghapusan transaksi & urungkan', () async {
    await addSample();
    final n = env.container.read(transactionsProvider.notifier);
    final target = env.container.read(transactionsProvider).value!.first;

    await n.remove(target.id);
    expect(env.transactions.items.containsKey(target.id), isFalse);
    expect(env.container.read(transactionsProvider).value!.length, 1);
    expect(env.container.read(dashboardProvider).value!.overall.balance, 1500000);

    await n.restore(target);
    expect(env.container.read(transactionsProvider).value!.length, 2);
  });

  test('Statistik ikut diperbarui setelah transaksi berubah', () async {
    await addSample();
    final stats = env.container.read(statisticsProvider).value!;
    expect(stats.summary.totalIncome, 1500000);
    expect(stats.summary.totalExpense, 15000);
    expect(stats.topExpenseCategory!.categoryId, 'exp_makanan');
  });

  test('Pencarian & filter transaksi', () async {
    await addSample();
    final f = env.container.read(transactionFilterProvider.notifier);

    f.setQuery('warung');
    expect(env.container.read(filteredTransactionsProvider).value!.length, 1);

    f.setQuery('');
    f.setType(TransactionType.income);
    final incomes = env.container.read(filteredTransactionsProvider).value!;
    expect(incomes.single.categoryId, 'inc_uang_saku');

    f.reset();
    f.setCategories({'exp_makanan'});
    expect(env.container.read(filteredTransactionsProvider).value!.length, 1);

    f.reset();
    f.setDateRange(DateTime(2026, 11, 10), DateTime(2026, 11, 13));
    expect(env.container.read(filteredTransactionsProvider).value!.length, 1);

    final groups = groupByDate(env.container.read(transactionsProvider).value!);
    expect(groups.length, 2);
    expect(groups.first.net, -15000);
  });

  test('Anggaran: simpan, hitung pemakaian, dan hapus', () async {
    await addSample();
    final budgets = env.container.read(budgetsProvider.notifier);
    await env.container.read(budgetsProvider.future);

    await budgets.setBudget(BudgetModel.totalKey, 1000000);
    await budgets.setBudget('exp_makanan', 16000);

    final overview = env.container.read(budgetOverviewProvider).value!;
    expect(overview.totalUsage!.remaining, 985000);
    final makanan = overview.categories.single;
    expect(makanan.usage.spent, 15000);
    expect(makanan.usage.percent, 94);

    // Mengubah nominal tidak menggandakan entri
    await budgets.setBudget('exp_makanan', 50000);
    expect(env.budgets.items.length, 2);

    await budgets.removeBudget(makanan.budget.id);
    expect(env.budgets.items.length, 1);
  });
}
