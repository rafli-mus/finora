import 'currency_formatter.dart';
import 'date_utils.dart';

/// Validasi form. Mengembalikan pesan kesalahan berbahasa Indonesia,
/// atau `null` jika valid.
abstract final class Validators {
  /// Batas atas nominal satu transaksi: Rp999.999.999.999.
  static const int maxAmount = 999999999999;

  static String? amount(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Nominal wajib diisi';
    final value = CurrencyFormatter.parse(raw);
    if (value == null) return 'Nominal harus berupa angka';
    if (value <= 0) return 'Nominal harus lebih dari nol';
    if (value > maxAmount) return 'Nominal terlalu besar';
    return null;
  }

  static String? category(String? categoryId) =>
      (categoryId == null || categoryId.isEmpty) ? 'Kategori wajib dipilih' : null;

  /// Tanggal wajib ada dan tidak boleh melewati hari ini (WIB).
  static String? date(DateTime? date, DateTime today) {
    if (date == null) return 'Tanggal wajib diisi';
    if (date.year < 2000) return 'Tanggal tidak valid';
    if (DateUtilsId.dateOnly(date).isAfter(DateUtilsId.dateOnly(today))) {
      return 'Tanggal tidak boleh melebihi hari ini';
    }
    return null;
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Nama wajib diisi';
    if (v.length < 2) return 'Nama terlalu pendek';
    if (v.length > 50) return 'Nama maksimal 50 karakter';
    return null;
  }

  static final RegExp _emailPattern =
      RegExp(r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email wajib diisi';
    if (!_emailPattern.hasMatch(v)) return 'Format email belum benar';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Kata sandi wajib diisi';
    if (v.length < 8) return 'Kata sandi minimal 8 karakter';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Ulangi kata sandi';
    if (value != original) return 'Kata sandi tidak sama';
    return null;
  }

  static String? categoryName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Nama kategori wajib diisi';
    if (v.length > 30) return 'Nama kategori maksimal 30 karakter';
    return null;
  }
}
