import 'package:flutter/services.dart';

import 'currency_formatter.dart';

/// Memformat input nominal secara langsung saat mengetik: `1500000` →
/// `1.500.000`. Hanya menerima digit dan membatasi panjang angka.
class ThousandsInputFormatter extends TextInputFormatter {
  ThousandsInputFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > maxDigits) return oldValue;
    // Hilangkan nol di depan, contoh "0005" -> "5".
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final formatted = CurrencyFormatter.formatNumber(int.parse(digits));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
