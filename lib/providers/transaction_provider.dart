import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/id_generator.dart';
import '../database/app_database.dart';
import '../models/payment_method.dart';
import '../models/transaction_model.dart';
import '../models/transaction_type.dart';
import 'auth_provider.dart';
import 'budget_provider.dart';
import 'core_providers.dart';

/// Seluruh transaksi milik pengguna aktif, terbaru lebih dulu.
///
/// Beranda, Statistik, dan Anggaran membaca provider ini sehingga otomatis
/// diperbarui setiap kali transaksi ditambah, diubah, atau dihapus.
final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<TransactionModel>>(
  TransactionsNotifier.new,
);

class TransactionsNotifier extends AsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const [];
    return ref.watch(transactionRepositoryProvider).getAll(userId);
  }

  Future<void> _reload() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      state = const AsyncData([]);
      return;
    }
    state = AsyncData(
      await ref.read(transactionRepositoryProvider).getAll(userId),
    );
  }

  /// Menambah transaksi baru, mengembalikan transaksi yang tersimpan.
  Future<TransactionModel> add({
    required TransactionType type,
    required int amount,
    required String categoryId,
    required PaymentMethod paymentMethod,
    required DateTime date,
    required String note,
  }) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      throw StateError('Pengguna belum masuk');
    }
    final now = ref.read(clockProvider).now();
    final tx = TransactionModel(
      id: IdGenerator.generate('trx_'),
      userId: userId,
      type: type,
      amount: amount,
      categoryId: categoryId,
      paymentMethod: paymentMethod,
      date: DateTime(date.year, date.month, date.day),
      note: note.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await ref.read(transactionRepositoryProvider).add(tx);
    await _reload();
    return tx;
  }

  Future<TransactionModel> edit(TransactionModel updated) async {
    final tx = updated.copyWith(
      note: updated.note.trim(),
      updatedAt: ref.read(clockProvider).now(),
    );
    await ref.read(transactionRepositoryProvider).update(tx);
    await _reload();
    return tx;
  }

  Future<void> remove(String id) async {
    // Hapus dari state lebih dulu (optimistis) agar UI langsung responsif,
    // misalnya saat item digeser untuk dihapus.
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.where((t) => t.id != id).toList());
    }
    await ref.read(transactionRepositoryProvider).delete(id);
    await _reload();
  }

  /// Mengembalikan transaksi yang baru dihapus (fitur "Urungkan").
  Future<void> restore(TransactionModel tx) async {
    await ref.read(transactionRepositoryProvider).add(tx);
    await _reload();
  }

  /// Menghapus seluruh transaksi & anggaran pengguna aktif.
  Future<void> clearAll() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await ref.read(transactionRepositoryProvider).deleteAllForUser(userId);
    await ref.read(budgetRepositoryProvider).deleteAllForUser(userId);
    await _reload();
    ref.invalidate(budgetsProvider);
  }

  /// Mengisi ulang data demo untuk pengguna aktif.
  Future<void> loadDemoData() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await AppDatabase.seedDemoData(
      ref.read(databaseProvider),
      userId,
      ref.read(clockProvider).today(),
    );
    await _reload();
    ref.invalidate(budgetsProvider);
  }
}

/// Satu transaksi berdasarkan id (untuk halaman detail).
final transactionByIdProvider =
    Provider.family<TransactionModel?, String>((ref, id) {
  final list = ref.watch(transactionsProvider).value;
  if (list == null) return null;
  for (final t in list) {
    if (t.id == id) return t;
  }
  return null;
});
