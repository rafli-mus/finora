import 'package:finora/models/budget_model.dart';
import 'package:finora/models/finance_summary.dart';
import 'package:finora/models/transaction_type.dart';
import 'package:finora/services/finance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  const inc = TransactionType.income;
  const exp = TransactionType.expense;

  final sample = [
    tx(id: '1', type: inc, amount: 1500000, date: DateTime(2026, 11, 1), categoryId: 'inc_uang_saku'),
    tx(id: '2', type: inc, amount: 750000, date: DateTime(2026, 11, 3), categoryId: 'inc_freelance'),
    tx(id: '3', type: exp, amount: 250000, date: DateTime(2026, 11, 4), categoryId: 'exp_makanan'),
    tx(id: '4', type: exp, amount: 150000, date: DateTime(2026, 11, 5), categoryId: 'exp_transportasi'),
    tx(id: '5', type: exp, amount: 300000, date: DateTime(2026, 11, 6), categoryId: 'exp_belanja'),
    tx(id: '6', type: exp, amount: 100000, date: DateTime(2026, 10, 20), categoryId: 'exp_makanan'),
  ];

  group('Perhitungan saldo', () {
    test('saldo = total pemasukan - total pengeluaran', () {
      final s = FinanceCalculator.summarize(sample);
      expect(s.totalIncome, 2250000);
      expect(s.totalExpense, 800000);
      expect(s.balance, 1450000);
    });

    test('daftar kosong menghasilkan nol', () {
      expect(FinanceCalculator.summarize(const []), FinanceSummary.empty);
    });

    test('saldo bisa negatif', () {
      final s = FinanceCalculator.summarize([
        tx(id: 'a', type: inc, amount: 100000, date: DateTime(2026, 11, 1)),
        tx(id: 'b', type: exp, amount: 150000, date: DateTime(2026, 11, 1)),
      ]);
      expect(s.balance, -50000);
    });

    test('filter per bulan', () {
      final nov = FinanceCalculator.inMonth(sample, DateTime(2026, 11, 13));
      expect(nov.length, 5);
      final oct = FinanceCalculator.summarize(
        FinanceCalculator.inMonth(sample, DateTime(2026, 10, 1)),
      );
      expect(oct.totalExpense, 100000);
    });

    test('rasio tabungan', () {
      final s = FinanceCalculator.summarize(
        FinanceCalculator.inMonth(sample, DateTime(2026, 11, 1)),
      );
      // (2.250.000 - 700.000) / 2.250.000
      expect(s.savingRate, closeTo(0.6889, 0.001));
    });
  });

  group('Seri bulanan', () {
    test('6 bulan terakhir berurutan dengan bulan berjalan di akhir', () {
      final series = FinanceCalculator.monthlySeries(sample, DateTime(2026, 11, 13));
      expect(series.length, 6);
      expect(series.first.label, 'Jun');
      expect(series.last.label, 'Nov');
      expect(series.last.income, 2250000);
      expect(series.last.expense, 700000);
      expect(series[4].expense, 100000);
    });
  });

  group('Total per kategori', () {
    test('diurutkan dari pengeluaran terbesar', () {
      final totals = FinanceCalculator.totalsByCategory(sample);
      expect(totals.first.categoryId, 'exp_makanan');
      expect(totals.first.amount, 350000);
      expect(totals.first.count, 2);
      final shares = totals.fold<double>(0, (s, t) => s + t.share);
      expect(shares, closeTo(1, 0.0001));
    });
  });

  group('Perhitungan anggaran', () {
    test('status aman, hampir habis, dan terlampaui', () {
      final safe = FinanceCalculator.budgetUsage(limit: 400000, spent: 100000);
      expect(safe.status, BudgetStatus.safe);
      expect(safe.remaining, 300000);
      expect(safe.percent, 25);

      final warning = FinanceCalculator.budgetUsage(limit: 400000, spent: 320000);
      expect(warning.status, BudgetStatus.warning);
      expect(warning.percent, 80);

      final over = FinanceCalculator.budgetUsage(limit: 400000, spent: 450000);
      expect(over.status, BudgetStatus.over);
      expect(over.remaining, -50000);
      expect(over.percent, 113);
    });

    test('ambang peringatan dapat diatur', () {
      final u = FinanceCalculator.budgetUsage(
        limit: 100000,
        spent: 75000,
        thresholdPercent: 70,
      );
      expect(u.status, BudgetStatus.warning);
      final u2 = FinanceCalculator.budgetUsage(
        limit: 100000,
        spent: 75000,
        thresholdPercent: 90,
      );
      expect(u2.status, BudgetStatus.safe);
    });

    test('ringkasan anggaran bulanan', () {
      final budgets = [
        const BudgetModel(id: 'b1', userId: 'u1', year: 2026, month: 11, categoryId: BudgetModel.totalKey, amount: 1000000),
        const BudgetModel(id: 'b2', userId: 'u1', year: 2026, month: 11, categoryId: 'exp_makanan', amount: 200000),
        const BudgetModel(id: 'b3', userId: 'u1', year: 2026, month: 11, categoryId: 'exp_transportasi', amount: 500000),
      ];
      final o = FinanceCalculator.budgetOverview(
        budgets: budgets,
        monthTransactions: FinanceCalculator.inMonth(sample, DateTime(2026, 11, 1)),
      );
      expect(o.spentTotal, 700000);
      expect(o.totalUsage!.remaining, 300000);
      expect(o.totalUsage!.status, BudgetStatus.safe);
      // Makanan 250.000 dari 200.000 → terlampaui, diurutkan paling atas.
      expect(o.categories.first.budget.categoryId, 'exp_makanan');
      expect(o.categories.first.usage.status, BudgetStatus.over);
      expect(o.alertCount, 1);
      expect(o.spentByCategory['exp_belanja'], 300000);
    });
  });
}
