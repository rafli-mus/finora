/// Format mata uang Rupiah (IDR).
///
/// Contoh: `Rp5.250.000`, `-Rp15.000`, `+Rp1.500.000`.
abstract final class CurrencyFormatter {
  static const String symbol = 'Rp';

  /// Memformat angka dengan pemisah ribuan titik, contoh: `1.500.000`.
  static String formatNumber(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final fromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write('.');
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }

  /// Memformat nominal Rupiah, contoh: `Rp5.250.000`.
  ///
  /// Jika [showSign] `true`, nilai positif diberi tanda `+`.
  static String format(int amount, {bool showSign = false}) {
    final body = '$symbol${formatNumber(amount.abs())}';
    if (amount < 0) return '-$body';
    if (showSign && amount > 0) return '+$body';
    return body;
  }

  /// Nominal transaksi bertanda sesuai jenisnya.
  static String signed(int amount, {required bool isIncome}) =>
      isIncome ? '+${format(amount)}' : '-${format(amount)}';

  /// Format ringkas untuk sumbu grafik, contoh: `Rp1,5 jt`, `Rp750 rb`.
  static String compact(int amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    String trim(double v) {
      final s = v.toStringAsFixed(1);
      final cleaned = s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
      return cleaned.replaceAll('.', ',');
    }

    if (abs >= 1000000000000) return '$sign$symbol${trim(abs / 1e12)} T';
    if (abs >= 1000000000) return '$sign$symbol${trim(abs / 1e9)} M';
    if (abs >= 1000000) return '$sign$symbol${trim(abs / 1e6)} jt';
    if (abs >= 1000) return '$sign$symbol${trim(abs / 1e3)} rb';
    return '$sign$symbol$abs';
  }

  /// Mengubah teks seperti `1.500.000` atau `Rp1.500.000` menjadi angka.
  /// Mengembalikan `null` jika tidak ada digit.
  static int? parse(String input) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }
}
