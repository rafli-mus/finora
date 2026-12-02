import 'transaction_type.dart';

/// Kategori pemasukan atau pengeluaran.
///
/// Kategori bawaan ([isDefault]) dapat diubah nama, ikon, dan warnanya,
/// tetapi tidak dapat dihapus. Kategori buatan pengguna dapat dihapus;
/// transaksi di dalamnya dipindahkan ke kategori "Lainnya".
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorValue,
    required this.isDefault,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final TransactionType type;
  final String iconKey;
  final int colorValue;
  final bool isDefault;
  final int sortOrder;

  /// ID kategori "Lainnya" untuk setiap jenis transaksi.
  static const String otherIncomeId = 'inc_lainnya';
  static const String otherExpenseId = 'exp_lainnya';

  static String otherIdFor(TransactionType type) =>
      type.isIncome ? otherIncomeId : otherExpenseId;

  CategoryModel copyWith({
    String? name,
    String? iconKey,
    int? colorValue,
    int? sortOrder,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      type: type,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'type': type.dbValue,
        'icon_key': iconKey,
        'color': colorValue,
        'is_default': isDefault ? 1 : 0,
        'sort_order': sortOrder,
      };

  factory CategoryModel.fromMap(Map<String, Object?> map) => CategoryModel(
        id: map['id'] as String,
        name: map['name'] as String,
        type: TransactionType.fromDb(map['type'] as String),
        iconKey: map['icon_key'] as String,
        colorValue: (map['color'] as num).toInt(),
        isDefault: (map['is_default'] as num).toInt() == 1,
        sortOrder: (map['sort_order'] as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is CategoryModel &&
      other.id == id &&
      other.name == name &&
      other.iconKey == iconKey &&
      other.colorValue == colorValue &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(id, name, iconKey, colorValue, sortOrder);
}
