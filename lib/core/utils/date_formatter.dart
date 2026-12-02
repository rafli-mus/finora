import 'date_utils.dart';

/// Format tanggal berbahasa Indonesia tanpa ketergantungan paket eksternal.
///
/// Format utama: `DD MMMM YYYY`, contoh `Jumat, 13 November 2026`.
abstract final class DateFormatterId {
  static const List<String> dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> shortDayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> shortMonthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String _dd(int day) => day.toString().padLeft(2, '0');

  static String dayName(DateTime d) => dayNames[d.weekday - 1];
  static String shortDayName(DateTime d) => shortDayNames[d.weekday - 1];
  static String monthName(int month) => monthNames[month - 1];
  static String shortMonthName(int month) => shortMonthNames[month - 1];

  /// `13 November 2026` (DD MMMM YYYY).
  static String date(DateTime d) =>
      '${_dd(d.day)} ${monthName(d.month)} ${d.year}';

  /// `Jumat, 13 November 2026`.
  static String fullDate(DateTime d) => '${dayName(d)}, ${date(d)}';

  /// `13 Nov 2026`.
  static String shortDate(DateTime d) =>
      '${_dd(d.day)} ${shortMonthName(d.month)} ${d.year}';

  /// `13 Nov`.
  static String dayMonth(DateTime d) =>
      '${_dd(d.day)} ${shortMonthName(d.month)}';

  /// `November 2026`.
  static String monthYear(DateTime d) => '${monthName(d.month)} ${d.year}';

  /// `14.30` — format jam Indonesia memakai titik.
  static String time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

  /// Label grup tanggal di daftar transaksi: "Hari ini", "Kemarin",
  /// atau `Jumat, 13 November 2026`.
  static String relativeDay(DateTime d, DateTime today) {
    final day = DateUtilsId.dateOnly(d);
    final t = DateUtilsId.dateOnly(today);
    if (DateUtilsId.isSameDay(day, t)) return 'Hari ini';
    if (DateUtilsId.isSameDay(day, DateTime(t.year, t.month, t.day - 1))) {
      return 'Kemarin';
    }
    return fullDate(day);
  }

  /// Sapaan berdasarkan jam WIB.
  static String greeting(DateTime now) {
    final h = now.hour;
    if (h >= 4 && h < 11) return 'Selamat pagi';
    if (h >= 11 && h < 15) return 'Selamat siang';
    if (h >= 15 && h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  /// Rentang singkat, contoh `09 – 15 Nov 2026`.
  static String range(DateTime start, DateTime endInclusive) {
    if (start.year == endInclusive.year && start.month == endInclusive.month) {
      return '${_dd(start.day)} – ${shortDate(endInclusive)}';
    }
    if (start.year == endInclusive.year) {
      return '${dayMonth(start)} – ${shortDate(endInclusive)}';
    }
    return '${shortDate(start)} – ${shortDate(endInclusive)}';
  }
}
