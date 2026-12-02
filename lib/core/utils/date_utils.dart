/// Utilitas tanggal untuk FINORA.
///
/// * Zona waktu default: **Asia/Jakarta (WIB, UTC+7)**. Indonesia tidak
///   memakai daylight saving time sehingga offset +7 jam selalu tetap.
/// * Awal minggu: **Senin**.
/// * Semua tanggal transaksi disimpan sebagai tanggal lokal WIB tanpa jam.
abstract final class DateUtilsId {
  static const Duration jakartaOffset = Duration(hours: 7);

  /// Mengubah waktu UTC menjadi "jam dinding" WIB.
  static DateTime toJakarta(DateTime utc) {
    final u = utc.toUtc().add(jakartaOffset);
    return DateTime(u.year, u.month, u.day, u.hour, u.minute, u.second,
        u.millisecond, u.microsecond);
  }

  /// Tanggal tanpa komponen jam.
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Senin pada minggu yang memuat [d].
  static DateTime startOfWeek(DateTime d) {
    final day = dateOnly(d);
    return DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));
  }

  static DateTime startOfMonth(DateTime d) => DateTime(d.year, d.month);
  static DateTime startOfNextMonth(DateTime d) => DateTime(d.year, d.month + 1);
  static DateTime startOfYear(DateTime d) => DateTime(d.year);

  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  /// Menambah [months] bulan ke awal bulan dari [d].
  static DateTime addMonths(DateTime d, int months) =>
      DateTime(d.year, d.month + months);

  /// `true` jika [d] berada di rentang [start, end).
  static bool inRange(DateTime d, DateTime start, DateTime end) =>
      !d.isBefore(start) && d.isBefore(end);

  /// Format penyimpanan: `YYYY-MM-DD`.
  static String toDbDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime fromDbDate(String value) {
    final parts = value.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}

/// Sumber waktu yang dapat diganti saat pengujian.
abstract class Clock {
  const Clock();

  /// Waktu sekarang dalam WIB.
  DateTime now();

  /// Tanggal hari ini (WIB) tanpa jam.
  DateTime today() => DateUtilsId.dateOnly(now());
}

/// Jam sistem yang dikonversi ke Asia/Jakarta.
class JakartaClock extends Clock {
  const JakartaClock();

  @override
  DateTime now() => DateUtilsId.toJakarta(DateTime.now().toUtc());
}

/// Jam tetap untuk pengujian.
class FixedClock extends Clock {
  const FixedClock(this.fixed);

  final DateTime fixed;

  @override
  DateTime now() => fixed;
}
