import '../../models/category_model.dart';
import '../../models/transaction_type.dart';

/// Kategori bawaan yang disesuaikan dengan kebiasaan finansial di Indonesia.
abstract final class DefaultCategories {
  static const List<CategoryModel> income = [
    CategoryModel(id: 'inc_gaji', name: 'Gaji', type: TransactionType.income, iconKey: 'payments', colorValue: 0xFF123C32, isDefault: true, sortOrder: 0),
    CategoryModel(id: 'inc_uang_saku', name: 'Uang Saku', type: TransactionType.income, iconKey: 'wallet', colorValue: 0xFF2F7D5B, isDefault: true, sortOrder: 1),
    CategoryModel(id: 'inc_usaha', name: 'Hasil Usaha', type: TransactionType.income, iconKey: 'storefront', colorValue: 0xFF0E7490, isDefault: true, sortOrder: 2),
    CategoryModel(id: 'inc_freelance', name: 'Freelance', type: TransactionType.income, iconKey: 'laptop', colorValue: 0xFF2563EB, isDefault: true, sortOrder: 3),
    CategoryModel(id: 'inc_beasiswa', name: 'Beasiswa', type: TransactionType.income, iconKey: 'school', colorValue: 0xFF7C3AED, isDefault: true, sortOrder: 4),
    CategoryModel(id: 'inc_bonus', name: 'Bonus', type: TransactionType.income, iconKey: 'emoji_events', colorValue: 0xFFF59E0B, isDefault: true, sortOrder: 5),
    CategoryModel(id: 'inc_hadiah', name: 'Hadiah', type: TransactionType.income, iconKey: 'gift', colorValue: 0xFFDB2777, isDefault: true, sortOrder: 6),
    CategoryModel(id: CategoryModel.otherIncomeId, name: 'Lainnya', type: TransactionType.income, iconKey: 'more', colorValue: 0xFF64748B, isDefault: true, sortOrder: 99),
  ];

  static const List<CategoryModel> expense = [
    CategoryModel(id: 'exp_makanan', name: 'Makanan & Minuman', type: TransactionType.expense, iconKey: 'restaurant', colorValue: 0xFFEA580C, isDefault: true, sortOrder: 0),
    CategoryModel(id: 'exp_transportasi', name: 'Transportasi', type: TransactionType.expense, iconKey: 'motorcycle', colorValue: 0xFF2563EB, isDefault: true, sortOrder: 1),
    CategoryModel(id: 'exp_belanja', name: 'Belanja', type: TransactionType.expense, iconKey: 'shopping_bag', colorValue: 0xFFDB2777, isDefault: true, sortOrder: 2),
    CategoryModel(id: 'exp_pendidikan', name: 'Pendidikan', type: TransactionType.expense, iconKey: 'school', colorValue: 0xFF7C3AED, isDefault: true, sortOrder: 3),
    CategoryModel(id: 'exp_pulsa', name: 'Pulsa & Internet', type: TransactionType.expense, iconKey: 'wifi', colorValue: 0xFF0E7490, isDefault: true, sortOrder: 4),
    CategoryModel(id: 'exp_listrik', name: 'Tagihan Listrik', type: TransactionType.expense, iconKey: 'bolt', colorValue: 0xFFF59E0B, isDefault: true, sortOrder: 5),
    CategoryModel(id: 'exp_rumah', name: 'Kebutuhan Rumah', type: TransactionType.expense, iconKey: 'home', colorValue: 0xFFA16207, isDefault: true, sortOrder: 6),
    CategoryModel(id: 'exp_kesehatan', name: 'Kesehatan', type: TransactionType.expense, iconKey: 'health', colorValue: 0xFFDC2626, isDefault: true, sortOrder: 7),
    CategoryModel(id: 'exp_hiburan', name: 'Hiburan', type: TransactionType.expense, iconKey: 'movie', colorValue: 0xFF16A34A, isDefault: true, sortOrder: 8),
    CategoryModel(id: 'exp_sedekah', name: 'Sedekah & Donasi', type: TransactionType.expense, iconKey: 'charity', colorValue: 0xFF123C32, isDefault: true, sortOrder: 9),
    CategoryModel(id: CategoryModel.otherExpenseId, name: 'Lainnya', type: TransactionType.expense, iconKey: 'more', colorValue: 0xFF64748B, isDefault: true, sortOrder: 99),
  ];

  static List<CategoryModel> get all => [...income, ...expense];
}
