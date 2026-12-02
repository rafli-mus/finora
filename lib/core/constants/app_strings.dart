/// Seluruh teks antarmuka FINORA dalam Bahasa Indonesia.
///
/// Dikumpulkan di satu tempat agar mudah dirapikan atau diterjemahkan
/// ke bahasa lain di masa depan.
abstract final class AppStrings {
  static const String appName = 'FINORA';
  static const String tagline = 'Kendalikan Keuanganmu.';
  static const String taglineEn = 'Take Control of Your Money.';
  static const String appDescription =
      'Pencatat keuangan pribadi modern yang dirancang untuk kebutuhan '
      'keuangan masyarakat Indonesia.';
  static const String version = '1.0.0';

  // Navigasi
  static const String navHome = 'Beranda';
  static const String navTransactions = 'Transaksi';
  static const String navBudget = 'Anggaran';
  static const String navProfile = 'Profil';

  // Judul halaman
  static const String statistics = 'Statistik';
  static const String settings = 'Pengaturan';
  static const String addTransaction = 'Tambah Transaksi';
  static const String editTransaction = 'Ubah Transaksi';
  static const String transactionDetail = 'Detail Transaksi';
  static const String editProfile = 'Ubah Profil';
  static const String manageCategories = 'Kelola Kategori';

  // Ringkasan
  static const String totalBalance = 'Total Saldo';
  static const String income = 'Pemasukan';
  static const String expense = 'Pengeluaran';
  static const String recentTransactions = 'Transaksi Terbaru';
  static const String seeAll = 'Lihat semua';
  static const String monthlyOverview = 'Arus Kas 6 Bulan';
  static const String thisMonth = 'Bulan ini';

  // Anggaran
  static const String monthlyBudget = 'Anggaran Bulanan';
  static const String remainingBudget = 'Sisa Anggaran';
  static const String categoryBudget = 'Anggaran per Kategori';
  static const String used = 'Terpakai';
  static const String budgetOver = 'Anggaran terlampaui';
  static const String budgetNearLimit = 'Anggaran hampir habis';
  static const String budgetSafe = 'Masih aman';

  // Form
  static const String amount = 'Nominal';
  static const String category = 'Kategori';
  static const String date = 'Tanggal';
  static const String note = 'Catatan';
  static const String paymentMethod = 'Metode Pembayaran';
  static const String saveTransaction = 'Simpan Transaksi';
  static const String saveChanges = 'Simpan Perubahan';
  static const String cancel = 'Batal';
  static const String delete = 'Hapus';
  static const String edit = 'Ubah';
  static const String save = 'Simpan';

  // Feedback
  static const String transactionSaved = 'Transaksi berhasil disimpan';
  static const String transactionUpdated = 'Transaksi berhasil diperbarui';
  static const String transactionDeleted = 'Transaksi dihapus';
  static const String deleteTransactionTitle = 'Hapus transaksi?';
  static const String deleteTransactionBody =
      'Transaksi yang dihapus tidak dapat dikembalikan. Saldo dan statistik '
      'akan dihitung ulang.';
  static const String genericError = 'Terjadi kesalahan. Silakan coba lagi.';
  static const String retry = 'Coba lagi';

  // Empty state
  static const String emptyTransactionsTitle = 'Belum ada transaksi';
  static const String emptyTransactionsBody =
      'Catat pemasukan atau pengeluaran pertamamu, misalnya uang saku atau '
      'makan siang di warung.';
  static const String emptySearchTitle = 'Transaksi tidak ditemukan';
  static const String emptySearchBody =
      'Coba ubah kata kunci atau atur ulang filter.';
  static const String emptyBudgetTitle = 'Belum ada anggaran kategori';
  static const String emptyBudgetBody =
      'Atur batas belanja per kategori agar pengeluaran lebih terkendali.';
  static const String emptyStatsTitle = 'Belum ada data pada periode ini';
  static const String emptyStatsBody =
      'Statistik akan muncul setelah kamu mencatat transaksi.';

  // Auth
  static const String login = 'Masuk';
  static const String register = 'Daftar';
  static const String logout = 'Keluar';
  static const String email = 'Email';
  static const String password = 'Kata sandi';
  static const String confirmPassword = 'Ulangi kata sandi';
  static const String fullName = 'Nama lengkap';
  static const String tryDemo = 'Coba dengan Akun Demo';
  static const String demoEmail = 'nadia@finora.id';
  static const String demoPassword = 'finora123';

  static const String demoDataNotice =
      'Data demo hanya contoh untuk mencoba aplikasi, bukan data keuangan '
      'sungguhan. Kamu bebas mengubah atau menghapusnya.';

  static const String paymentDisclaimer =
      'Metode pembayaran hanya untuk pencatatan. FINORA tidak memproses '
      'pembayaran sungguhan.';
}
