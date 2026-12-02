import 'package:finora/core/utils/currency_formatter.dart';
import 'package:finora/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter.format (Rupiah)', () {
    test('memakai titik sebagai pemisah ribuan tanpa spasi', () {
      expect(CurrencyFormatter.format(5250000), 'Rp5.250.000');
      expect(CurrencyFormatter.format(1500000), 'Rp1.500.000');
      expect(CurrencyFormatter.format(750000), 'Rp750.000');
      expect(CurrencyFormatter.format(125000), 'Rp125.000');
      expect(CurrencyFormatter.format(50000), 'Rp50.000');
      expect(CurrencyFormatter.format(2000), 'Rp2.000');
      expect(CurrencyFormatter.format(500), 'Rp500');
      expect(CurrencyFormatter.format(0), 'Rp0');
    });

    test('nilai negatif & tanda plus', () {
      expect(CurrencyFormatter.format(-15000), '-Rp15.000');
      expect(CurrencyFormatter.format(25000, showSign: true), '+Rp25.000');
      expect(CurrencyFormatter.format(0, showSign: true), 'Rp0');
    });

    test('nominal bertanda sesuai jenis transaksi', () {
      expect(CurrencyFormatter.signed(1500000, isIncome: true), '+Rp1.500.000');
      expect(CurrencyFormatter.signed(15000, isIncome: false), '-Rp15.000');
    });

    test('angka besar', () {
      expect(CurrencyFormatter.format(999999999999), 'Rp999.999.999.999');
      expect(CurrencyFormatter.formatNumber(1000000000), '1.000.000.000');
    });
  });

  group('CurrencyFormatter.compact', () {
    test('format ringkas untuk grafik', () {
      expect(CurrencyFormatter.compact(1500000), 'Rp1,5 jt');
      expect(CurrencyFormatter.compact(2000000), 'Rp2 jt');
      expect(CurrencyFormatter.compact(750000), 'Rp750 rb');
      expect(CurrencyFormatter.compact(12000), 'Rp12 rb');
      expect(CurrencyFormatter.compact(500), 'Rp500');
      expect(CurrencyFormatter.compact(2500000000), 'Rp2,5 M');
    });
  });

  group('CurrencyFormatter.parse', () {
    test('membaca teks berformat', () {
      expect(CurrencyFormatter.parse('1.500.000'), 1500000);
      expect(CurrencyFormatter.parse('Rp5.250.000'), 5250000);
      expect(CurrencyFormatter.parse(''), isNull);
      expect(CurrencyFormatter.parse('abc'), isNull);
    });
  });

  group('Validators.amount', () {
    test('nominal kosong', () {
      expect(Validators.amount(''), 'Nominal wajib diisi');
      expect(Validators.amount(null), 'Nominal wajib diisi');
    });

    test('nominal harus lebih dari nol', () {
      expect(Validators.amount('0'), 'Nominal harus lebih dari nol');
    });

    test('nominal valid', () {
      expect(Validators.amount('15.000'), isNull);
    });
  });
}
