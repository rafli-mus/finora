import 'package:finora/models/transaction_type.dart';
import 'package:finora/services/statistics_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  const inc = TransactionType.income;
  const exp = TransactionType.expense;
  final today = DateTime(2026, 11, 13); // Jumat

  final data = [
    tx(id: '1', type: inc, amount: 1500000, date: DateTime(2026, 11, 9)), // Senin
    tx(id: '2', type: exp, amount: 15000, date: DateTime(2026, 11, 9), categoryId: 'exp_makanan'),
    tx(id: '3', type: exp, amount: 25000, date: DateTime(2026, 11, 11), categoryId: 'exp_transportasi'),
    tx(id: '4', type: exp, amount: 12000, date: DateTime(2026, 11, 13), categoryId: 'exp_makanan'),
    tx(id: '5', type: exp, amount: 350000, date: DateTime(2026, 11, 2), categoryId: 'exp_rumah'),
    tx(id: '6', type: inc, amount: 750000, date: DateTime(2026, 3, 15)),
    tx(id: '7', type: exp, amount: 50000, date: DateTime(2025, 12, 31)),
  ];

  group('Periode statistik', () {
    test('mingguan dimulai Senin dan berisi 7 hari', () {
      final p = StatsPeriod.containing(StatsPeriodType.weekly, today);
      expect(p.start, DateTime(2026, 11, 9));
      expect(p.end, DateTime(2026, 11, 16));
      expect(p.days, 7);
      expect(p.label, '09 – 15 Nov 2026');
    });

    test('bulanan & tahunan', () {
      final m = StatsPeriod.containing(StatsPeriodType.monthly, today);
      expect(m.label, 'November 2026');
      expect(m.days, 30);
      final y = StatsPeriod.containing(StatsPeriodType.yearly, today);
      expect(y.label, 'Tahun 2026');
      expect(y.shift(-1).label, 'Tahun 2025');
    });

    test('pergeseran periode', () {
      final m = StatsPeriod.containing(StatsPeriodType.monthly, today).shift(-1);
      expect(m.label, 'Oktober 2026');
      final w = StatsPeriod.containing(StatsPeriodType.weekly, today).shift(1);
      expect(w.start, DateTime(2026, 11, 16));
    });
  });

  group('Perhitungan statistik', () {
    test('filter mingguan', () {
      final r = StatisticsService.compute(
        data,
        StatsPeriod.containing(StatsPeriodType.weekly, today),
        today: today,
      );
      expect(r.summary.totalIncome, 1500000);
      expect(r.summary.totalExpense, 52000);
      expect(r.summary.balance, 1448000);
      expect(r.buckets.length, 7);
      expect(r.buckets.first.label, 'Sen');
      expect(r.buckets.first.expense, 15000);
      expect(r.buckets[4].expense, 12000); // Jumat
      // Makanan: 15.000 + 12.000 = 27.000 > Transportasi 25.000
      expect(r.topExpenseCategory!.categoryId, 'exp_makanan');
      // 52.000 dibagi 5 hari yang sudah berjalan (Senin–Jumat)
      expect(r.averageDailyExpense, 10400);
    });

    test('filter bulanan dibagi per 7 hari', () {
      final r = StatisticsService.compute(
        data,
        StatsPeriod.containing(StatsPeriodType.monthly, today),
        today: today,
      );
      expect(r.summary.totalExpense, 402000);
      expect(r.buckets.length, 5);
      expect(r.buckets.first.label, '1–7');
      expect(r.buckets.last.label, '29–30');
      expect(r.topExpenseCategory!.categoryId, 'exp_rumah');
      expect(r.transactionCount, 5);
    });

    test('filter tahunan berisi 12 bulan', () {
      final r = StatisticsService.compute(
        data,
        StatsPeriod.containing(StatsPeriodType.yearly, today),
        today: today,
      );
      expect(r.buckets.length, 12);
      expect(r.buckets[2].income, 750000); // Maret
      expect(r.summary.totalIncome, 2250000);
      expect(r.summary.totalExpense, 402000);
    });

    test('periode tanpa data', () {
      final r = StatisticsService.compute(
        data,
        StatsPeriod.containing(StatsPeriodType.monthly, DateTime(2026, 6, 1)),
        today: today,
      );
      expect(r.isEmpty, isTrue);
      expect(r.topExpenseCategory, isNull);
      expect(r.summary.balance, 0);
    });
  });
}
