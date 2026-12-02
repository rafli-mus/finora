/// Anggaran bulanan.
///
/// Jika [categoryId] bernilai [totalKey], anggaran tersebut adalah total
/// anggaran bulanan. Selain itu, anggaran berlaku untuk satu kategori
/// pengeluaran.
class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.userId,
    required this.year,
    required this.month,
    required this.categoryId,
    required this.amount,
  });

  static const String totalKey = '_total';

  final String id;
  final String userId;
  final int year;
  final int month;
  final String categoryId;
  final int amount;

  bool get isTotal => categoryId == totalKey;

  BudgetModel copyWith({int? amount}) => BudgetModel(
        id: id,
        userId: userId,
        year: year,
        month: month,
        categoryId: categoryId,
        amount: amount ?? this.amount,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'year': year,
        'month': month,
        'category_id': categoryId,
        'amount': amount,
      };

  factory BudgetModel.fromMap(Map<String, Object?> map) => BudgetModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        year: (map['year'] as num).toInt(),
        month: (map['month'] as num).toInt(),
        categoryId: map['category_id'] as String,
        amount: (map['amount'] as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is BudgetModel &&
      other.id == id &&
      other.categoryId == categoryId &&
      other.amount == amount &&
      other.year == year &&
      other.month == month;

  @override
  int get hashCode => Object.hash(id, categoryId, amount, year, month);
}
