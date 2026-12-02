import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/id_generator.dart';
import '../models/category_model.dart';
import '../models/transaction_type.dart';
import 'budget_provider.dart';
import 'core_providers.dart';
import 'transaction_provider.dart';

/// Daftar kategori (bawaan + buatan pengguna).
final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<CategoryModel>>(
  CategoriesNotifier.new,
);

/// Peta id → kategori untuk pencarian cepat di UI.
final categoryMapProvider = Provider<Map<String, CategoryModel>>((ref) {
  final list = ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
  return {for (final c in list) c.id: c};
});

/// Kategori berdasarkan jenis transaksi.
final categoriesByTypeProvider =
    Provider.family<List<CategoryModel>, TransactionType>((ref, type) {
  final list = ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
  return list.where((c) => c.type == type).toList();
});

class CategoriesNotifier extends AsyncNotifier<List<CategoryModel>> {
  @override
  Future<List<CategoryModel>> build() =>
      ref.watch(categoryRepositoryProvider).getAll();

  Future<void> _reload() async {
    state = AsyncData(await ref.read(categoryRepositoryProvider).getAll());
  }

  Future<CategoryModel> add({
    required String name,
    required TransactionType type,
    required String iconKey,
    required int colorValue,
  }) async {
    final current = state.value ?? const <CategoryModel>[];
    final maxOrder = current
        .where((c) => c.type == type && c.sortOrder < 99)
        .fold<int>(0, (m, c) => c.sortOrder > m ? c.sortOrder : m);
    final category = CategoryModel(
      id: IdGenerator.generate('cat_'),
      name: name.trim(),
      type: type,
      iconKey: iconKey,
      colorValue: colorValue,
      isDefault: false,
      sortOrder: maxOrder + 1,
    );
    await ref.read(categoryRepositoryProvider).add(category);
    await _reload();
    return category;
  }

  Future<void> edit(CategoryModel category) async {
    await ref.read(categoryRepositoryProvider).update(category);
    await _reload();
  }

  /// Menghapus kategori buatan pengguna; transaksinya dipindah ke
  /// "Lainnya".
  Future<void> remove(CategoryModel category) async {
    if (category.isDefault) return;
    await ref.read(categoryRepositoryProvider).delete(
          category.id,
          fallbackCategoryId: CategoryModel.otherIdFor(category.type),
        );
    await _reload();
    ref.invalidate(transactionsProvider);
    ref.invalidate(budgetsProvider);
  }
}
