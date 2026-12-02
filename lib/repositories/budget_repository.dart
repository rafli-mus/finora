import '../models/budget_model.dart';

/// Kontrak penyimpanan anggaran bulanan.
abstract interface class BudgetRepository {
  Future<List<BudgetModel>> getForMonth(String userId, int year, int month);

  /// Menyimpan anggaran. Jika sudah ada anggaran untuk kombinasi
  /// pengguna/bulan/kategori yang sama, nilainya diganti.
  Future<void> upsert(BudgetModel budget);

  Future<void> delete(String id);

  Future<void> deleteAllForUser(String userId);
}
