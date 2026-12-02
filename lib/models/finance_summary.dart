/// Ringkasan pemasukan, pengeluaran, dan saldo.
class FinanceSummary {
  const FinanceSummary({required this.totalIncome, required this.totalExpense});

  static const FinanceSummary empty =
      FinanceSummary(totalIncome: 0, totalExpense: 0);

  final int totalIncome;
  final int totalExpense;

  /// Saldo bersih = pemasukan - pengeluaran.
  int get balance => totalIncome - totalExpense;

  /// Persentase pemasukan yang tersisa (tabungan). 0 jika tidak ada pemasukan.
  double get savingRate =>
      totalIncome == 0 ? 0 : (balance / totalIncome).clamp(-1.0, 1.0);

  @override
  bool operator ==(Object other) =>
      other is FinanceSummary &&
      other.totalIncome == totalIncome &&
      other.totalExpense == totalExpense;

  @override
  int get hashCode => Object.hash(totalIncome, totalExpense);

  @override
  String toString() =>
      'FinanceSummary(income: $totalIncome, expense: $totalExpense)';
}

/// Total arus kas pada satu bucket grafik (hari/minggu/bulan).
class ChartBucket {
  const ChartBucket({
    required this.label,
    required this.start,
    required this.end,
    required this.income,
    required this.expense,
  });

  final String label;

  /// Awal bucket (inklusif).
  final DateTime start;

  /// Akhir bucket (eksklusif).
  final DateTime end;
  final int income;
  final int expense;

  int get net => income - expense;
}

/// Total pengeluaran (atau pemasukan) per kategori.
class CategoryTotal {
  const CategoryTotal({
    required this.categoryId,
    required this.amount,
    required this.share,
    required this.count,
  });

  final String categoryId;
  final int amount;

  /// Porsi terhadap total (0..1).
  final double share;
  final int count;
}

/// Status penggunaan anggaran.
enum BudgetStatus { safe, warning, over }

/// Hasil perhitungan penggunaan anggaran.
class BudgetUsage {
  const BudgetUsage({
    required this.limit,
    required this.spent,
    required this.status,
  });

  final int limit;
  final int spent;
  final BudgetStatus status;

  int get remaining => limit - spent;

  /// Rasio pemakaian (bisa > 1 jika terlampaui).
  double get ratio {
    if (limit <= 0) return spent > 0 ? 1.0 : 0.0;
    return spent / limit;
  }

  /// Persentase bulat untuk ditampilkan, contoh: 76.
  int get percent => (ratio * 100).round();
}
