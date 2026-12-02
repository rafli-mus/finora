import '../core/utils/date_utils.dart';
import '../models/budget_model.dart';
import '../models/payment_method.dart';
import '../models/transaction_model.dart';
import '../models/transaction_type.dart';

/// Data demo realistis untuk akun contoh "Nadia Putri" (mahasiswi yang juga
/// mengambil pekerjaan freelance).
///
/// **Hanya contoh.** Data ini bukan data keuangan sungguhan dan dapat diubah
/// atau dihapus kapan saja dari aplikasi.
abstract final class DemoData {
  static const String demoUserId = 'demo_nadia';
  static const String demoUserName = 'Nadia Putri';

  /// Membuat transaksi demo untuk 3 bulan terakhir relatif terhadap [today].
  /// Transaksi tidak pernah melewati [today].
  static List<TransactionModel> transactions({
    required String userId,
    required DateTime today,
  }) {
    final result = <TransactionModel>[];
    final t = DateUtilsId.dateOnly(today);
    var counter = 0;

    void add(
      DateTime month,
      int day,
      TransactionType type,
      int amount,
      String categoryId,
      PaymentMethod method,
      String note,
    ) {
      final maxDay = DateUtilsId.daysInMonth(month.year, month.month);
      if (day > maxDay) return;
      final date = DateTime(month.year, month.month, day);
      if (date.isAfter(t)) return;
      counter++;
      final created = date.add(Duration(hours: 7 + (counter % 13), minutes: (counter * 7) % 60));
      result.add(TransactionModel(
        id: 'demo_${DateUtilsId.toDbDate(date)}_$counter',
        userId: userId,
        type: type,
        amount: amount,
        categoryId: categoryId,
        paymentMethod: method,
        date: date,
        note: note,
        createdAt: created,
        updatedAt: created,
      ));
    }

    const inc = TransactionType.income;
    const exp = TransactionType.expense;

    for (var offset = -2; offset <= 0; offset++) {
      final m = DateUtilsId.addMonths(t, offset);

      // Pemasukan
      add(m, 1, inc, 1500000, 'inc_uang_saku', PaymentMethod.bankTransfer, 'Uang saku bulanan');
      add(m, 15, inc, 750000, 'inc_freelance', PaymentMethod.bankTransfer, 'Desain feed Instagram UMKM');

      // Pengeluaran rutin
      add(m, 1, exp, 50000, 'exp_pulsa', PaymentMethod.dana, 'Paket internet');
      add(m, 2, exp, 350000, 'exp_rumah', PaymentMethod.qris, 'Belanja kebutuhan bulanan');
      add(m, 7, exp, 100000, 'exp_listrik', PaymentMethod.bankTransfer, 'Token listrik kos');
      for (final d in [3, 5, 8, 10, 12, 15, 17, 19, 22, 24, 26, 29]) {
        add(m, d, exp, 15000, 'exp_makanan', PaymentMethod.cash, 'Makan di warung');
      }
      for (final d in [4, 9, 14, 20, 25]) {
        add(m, d, exp, 12000, 'exp_makanan', PaymentMethod.gopay, 'Beli kopi');
      }
      for (final d in [6, 13, 20, 27]) {
        add(m, d, exp, 25000, 'exp_transportasi', PaymentMethod.cash, 'Bensin motor');
        add(m, d, exp, 2000, 'exp_transportasi', PaymentMethod.cash, 'Parkir');
      }
      add(m, 11, exp, 50000, 'exp_hiburan', PaymentMethod.shopeePay, 'Nonton bioskop');
      add(m, 16, exp, 20000, 'exp_sedekah', PaymentMethod.cash, 'Sedekah Jumat');
      add(m, 18, exp, 35000, 'exp_pendidikan', PaymentMethod.cash, 'Fotokopi & buku');

      if (offset == -2) {
        add(m, 5, inc, 1000000, 'inc_beasiswa', PaymentMethod.bankTransfer, 'Beasiswa semester');
        add(m, 9, exp, 1500000, 'exp_pendidikan', PaymentMethod.bankTransfer, 'Pembayaran UKT');
      }
      if (offset == -1) {
        add(m, 21, exp, 28000, 'exp_kesehatan', PaymentMethod.cash, 'Obat flu di apotek');
        add(m, 23, exp, 150000, 'exp_belanja', PaymentMethod.ovo, 'Beli kemeja kuliah');
      }
      if (offset == 0) {
        add(m, 10, inc, 200000, 'inc_hadiah', PaymentMethod.dana, 'Hadiah lomba desain');
        add(m, 12, exp, 85000, 'exp_belanja', PaymentMethod.qris, 'Sandal & kaos kaki');
      }
    }

    result.sort((a, b) {
      final c = b.date.compareTo(a.date);
      return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
    });
    return result;
  }

  /// Anggaran demo untuk bulan berjalan.
  static List<BudgetModel> budgets({
    required String userId,
    required DateTime today,
  }) {
    BudgetModel b(String categoryId, int amount) => BudgetModel(
          id: 'demo_budget_${today.year}_${today.month}_$categoryId',
          userId: userId,
          year: today.year,
          month: today.month,
          categoryId: categoryId,
          amount: amount,
        );
    return [
      b(BudgetModel.totalKey, 2000000),
      b('exp_makanan', 400000),
      b('exp_transportasi', 200000),
      b('exp_rumah', 400000),
      b('exp_pulsa', 60000),
      b('exp_hiburan', 100000),
      b('exp_belanja', 150000),
    ];
  }
}
