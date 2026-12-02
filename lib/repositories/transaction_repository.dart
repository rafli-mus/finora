import '../models/transaction_model.dart';

/// Kontrak penyimpanan transaksi.
///
/// UI dan provider hanya bergantung pada kontrak ini, sehingga implementasi
/// lokal (SQLite) dapat diganti/ditambah implementasi API backend tanpa
/// mengubah layar.
abstract interface class TransactionRepository {
  /// Semua transaksi milik [userId], terbaru lebih dulu.
  Future<List<TransactionModel>> getAll(String userId);

  Future<TransactionModel?> getById(String id);

  Future<void> add(TransactionModel transaction);

  Future<void> update(TransactionModel transaction);

  Future<void> delete(String id);

  /// Menghapus seluruh transaksi milik [userId].
  Future<void> deleteAllForUser(String userId);
}
