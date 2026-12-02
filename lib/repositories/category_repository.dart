import '../models/category_model.dart';

/// Kontrak penyimpanan kategori.
abstract interface class CategoryRepository {
  Future<List<CategoryModel>> getAll();

  Future<void> add(CategoryModel category);

  Future<void> update(CategoryModel category);

  /// Menghapus kategori buatan pengguna. Transaksi di kategori tersebut
  /// dipindahkan ke [fallbackCategoryId] dan anggarannya dihapus.
  Future<void> delete(String id, {required String fallbackCategoryId});
}
