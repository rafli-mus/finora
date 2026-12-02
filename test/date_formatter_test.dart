import 'package:finora/core/utils/date_formatter.dart';
import 'package:finora/core/utils/date_utils.dart';
import 'package:finora/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final friday = DateTime(2026, 11, 13);

  group('DateFormatterId', () {
    test('format DD MMMM YYYY berbahasa Indonesia', () {
      expect(DateFormatterId.fullDate(friday), 'Jumat, 13 November 2026');
      expect(DateFormatterId.date(DateTime(2026, 8, 5)), '05 Agustus 2026');
      expect(DateFormatterId.monthYear(friday), 'November 2026');
      expect(DateFormatterId.shortDate(friday), '13 Nov 2026');
    });

    test('label relatif hari ini / kemarin', () {
      expect(DateFormatterId.relativeDay(friday, friday), 'Hari ini');
      expect(DateFormatterId.relativeDay(DateTime(2026, 11, 12), friday), 'Kemarin');
      expect(
        DateFormatterId.relativeDay(DateTime(2026, 11, 10), friday),
        'Selasa, 10 November 2026',
      );
    });

    test('jam memakai titik', () {
      expect(DateFormatterId.time(DateTime(2026, 11, 13, 14, 5)), '14.05');
    });

    test('sapaan berdasarkan jam', () {
      expect(DateFormatterId.greeting(DateTime(2026, 1, 1, 7)), 'Selamat pagi');
      expect(DateFormatterId.greeting(DateTime(2026, 1, 1, 12)), 'Selamat siang');
      expect(DateFormatterId.greeting(DateTime(2026, 1, 1, 16)), 'Selamat sore');
      expect(DateFormatterId.greeting(DateTime(2026, 1, 1, 20)), 'Selamat malam');
    });
  });

  group('DateUtilsId', () {
    test('awal minggu adalah hari Senin', () {
      expect(DateUtilsId.startOfWeek(friday), DateTime(2026, 11, 9));
      // Minggu tetap masuk minggu yang dimulai Senin sebelumnya.
      expect(DateUtilsId.startOfWeek(DateTime(2026, 11, 15)), DateTime(2026, 11, 9));
      expect(DateUtilsId.startOfWeek(DateTime(2026, 11, 9)), DateTime(2026, 11, 9));
    });

    test('konversi ke Asia/Jakarta (UTC+7)', () {
      final utc = DateTime.utc(2026, 11, 13, 20, 30);
      final wib = DateUtilsId.toJakarta(utc);
      expect(wib.year, 2026);
      expect(wib.month, 11);
      expect(wib.day, 14);
      expect(wib.hour, 3);
      expect(wib.minute, 30);
    });

    test('format penyimpanan YYYY-MM-DD', () {
      expect(DateUtilsId.toDbDate(DateTime(2026, 3, 7)), '2026-03-07');
      expect(DateUtilsId.fromDbDate('2026-03-07'), DateTime(2026, 3, 7));
    });

    test('jumlah hari dalam bulan', () {
      expect(DateUtilsId.daysInMonth(2026, 2), 28);
      expect(DateUtilsId.daysInMonth(2028, 2), 29);
      expect(DateUtilsId.daysInMonth(2026, 11), 30);
    });
  });

  group('Validators.date', () {
    test('tanggal wajib valid dan tidak di masa depan', () {
      expect(Validators.date(null, friday), 'Tanggal wajib diisi');
      expect(Validators.date(DateTime(2026, 11, 14), friday),
          'Tanggal tidak boleh melebihi hari ini');
      expect(Validators.date(friday, friday), isNull);
    });
  });
}
