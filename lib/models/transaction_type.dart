/// Jenis transaksi.
enum TransactionType {
  income('income', 'Pemasukan'),
  expense('expense', 'Pengeluaran');

  const TransactionType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  bool get isIncome => this == TransactionType.income;
  bool get isExpense => this == TransactionType.expense;

  static TransactionType fromDb(String value) => TransactionType.values
      .firstWhere((t) => t.dbValue == value, orElse: () => TransactionType.expense);
}
