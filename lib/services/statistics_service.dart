import '../core/utils/date_formatter.dart';
import '../core/utils/date_utils.dart';
import '../models/finance_summary.dart';
import '../models/transaction_model.dart';
import '../models/transaction_type.dart';
import 'finance_calculator.dart';

/// Jenis periode statistik.
enum StatsPeriodType {
  weekly('Mingguan'),
  monthly('Bulanan'),
  yearly('Tahunan');

  const StatsPeriodType(this.label);

  final String label;
}

/// Rentang waktu statistik [start, end).
class StatsPeriod {
  const StatsPeriod({
    required this.type,
    required this.start,
    required this.end,
  });

  /// Periode yang memuat [anchor]. Minggu dimulai hari Senin.
  factory StatsPeriod.containing(StatsPeriodType type, DateTime anchor) {
    switch (type) {
      case StatsPeriodType.weekly:
        final s = DateUtilsId.startOfWeek(anchor);
        return StatsPeriod(
          type: type,
          start: s,
          end: DateTime(s.year, s.month, s.day + 7),
        );
      case StatsPeriodType.monthly:
        return StatsPeriod(
          type: type,
          start: DateUtilsId.startOfMonth(anchor),
          end: DateUtilsId.startOfNextMonth(anchor),
        );
      case StatsPeriodType.yearly:
        return StatsPeriod(
          type: type,
          start: DateTime(anchor.year),
          end: DateTime(anchor.year + 1),
        );
    }
  }

  final StatsPeriodType type;
  final DateTime start;
  final DateTime end;

  DateTime get endInclusive => DateTime(end.year, end.month, end.day - 1);

  /// Periode sebelum/sesudah.
  StatsPeriod shift(int delta) {
    switch (type) {
      case StatsPeriodType.weekly:
        return StatsPeriod.containing(
            type, DateTime(start.year, start.month, start.day + 7 * delta));
      case StatsPeriodType.monthly:
        return StatsPeriod.containing(type, DateUtilsId.addMonths(start, delta));
      case StatsPeriodType.yearly:
        return StatsPeriod.containing(type, DateTime(start.year + delta));
    }
  }

  bool contains(DateTime d) => DateUtilsId.inRange(d, start, end);

  /// Label periode untuk ditampilkan.
  String get label {
    switch (type) {
      case StatsPeriodType.weekly:
        return DateFormatterId.range(start, endInclusive);
      case StatsPeriodType.monthly:
        return DateFormatterId.monthYear(start);
      case StatsPeriodType.yearly:
        return 'Tahun ${start.year}';
    }
  }

  /// Jumlah hari dalam periode.
  int get days => DateTime.utc(end.year, end.month, end.day)
      .difference(DateTime.utc(start.year, start.month, start.day))
      .inDays;

  @override
  bool operator ==(Object other) =>
      other is StatsPeriod &&
      other.type == type &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(type, start, end);
}

/// Hasil statistik untuk satu periode.
class StatisticsResult {
  const StatisticsResult({
    required this.period,
    required this.summary,
    required this.buckets,
    required this.expenseByCategory,
    required this.incomeByCategory,
    required this.transactionCount,
    required this.averageDailyExpense,
  });

  final StatsPeriod period;
  final FinanceSummary summary;
  final List<ChartBucket> buckets;
  final List<CategoryTotal> expenseByCategory;
  final List<CategoryTotal> incomeByCategory;
  final int transactionCount;
  final int averageDailyExpense;

  /// Kategori pengeluaran terbesar (atau `null` jika tidak ada pengeluaran).
  CategoryTotal? get topExpenseCategory =>
      expenseByCategory.isEmpty ? null : expenseByCategory.first;

  bool get isEmpty => transactionCount == 0;
}

abstract final class StatisticsService {
  /// Menghitung statistik untuk [period].
  ///
  /// [today] dipakai untuk menghitung rata-rata harian periode berjalan
  /// (hanya hari yang sudah lewat yang dihitung).
  static StatisticsResult compute(
    Iterable<TransactionModel> all,
    StatsPeriod period, {
    required DateTime today,
  }) {
    final txs = FinanceCalculator.inRange(all, period.start, period.end);
    final summary = FinanceCalculator.summarize(txs);
    final buckets = _buckets(txs, period);

    final t = DateUtilsId.dateOnly(today);
    var elapsedDays = period.days;
    if (period.contains(t)) {
      elapsedDays = DateTime.utc(t.year, t.month, t.day)
              .difference(DateTime.utc(
                  period.start.year, period.start.month, period.start.day))
              .inDays +
          1;
    } else if (period.start.isAfter(t)) {
      elapsedDays = 0;
    }

    return StatisticsResult(
      period: period,
      summary: summary,
      buckets: buckets,
      expenseByCategory: FinanceCalculator.totalsByCategory(txs),
      incomeByCategory: FinanceCalculator.totalsByCategory(
        txs,
        type: TransactionType.income,
      ),
      transactionCount: txs.length,
      averageDailyExpense:
          elapsedDays <= 0 ? 0 : (summary.totalExpense / elapsedDays).round(),
    );
  }

  static List<ChartBucket> _buckets(
    List<TransactionModel> txs,
    StatsPeriod period,
  ) {
    final ranges = <(String, DateTime, DateTime)>[];
    switch (period.type) {
      case StatsPeriodType.weekly:
        for (var i = 0; i < 7; i++) {
          final s = DateTime(
              period.start.year, period.start.month, period.start.day + i);
          ranges.add((
            DateFormatterId.shortDayNames[i],
            s,
            DateTime(s.year, s.month, s.day + 1),
          ));
        }
      case StatsPeriodType.monthly:
        // Dibagi per 7 hari: 1–7, 8–14, 15–21, 22–28, 29–akhir.
        final lastDay =
            DateUtilsId.daysInMonth(period.start.year, period.start.month);
        for (var startDay = 1; startDay <= lastDay; startDay += 7) {
          final endDay = (startDay + 6).clamp(1, lastDay);
          ranges.add((
            startDay == endDay ? '$startDay' : '$startDay–$endDay',
            DateTime(period.start.year, period.start.month, startDay),
            DateTime(period.start.year, period.start.month, endDay + 1),
          ));
        }
      case StatsPeriodType.yearly:
        for (var m = 1; m <= 12; m++) {
          ranges.add((
            DateFormatterId.shortMonthName(m),
            DateTime(period.start.year, m),
            DateTime(period.start.year, m + 1),
          ));
        }
    }

    final buckets = <ChartBucket>[];
    for (final (label, start, end) in ranges) {
      final s = FinanceCalculator.summarize(
        FinanceCalculator.inRange(txs, start, end),
      );
      buckets.add(ChartBucket(
        label: label,
        start: start,
        end: end,
        income: s.totalIncome,
        expense: s.totalExpense,
      ));
    }
    return buckets;
  }
}
