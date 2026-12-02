import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

/// Lokalisasi Material Bahasa Indonesia dengan **awal minggu hari Senin**
/// (dipakai kalender pemilih tanggal).
class _MaterialLocalizationIdMonday extends MaterialLocalizationId {
  const _MaterialLocalizationIdMonday({
    required super.fullYearFormat,
    required super.compactDateFormat,
    required super.shortDateFormat,
    required super.mediumDateFormat,
    required super.longDateFormat,
    required super.yearMonthFormat,
    required super.shortMonthDayFormat,
    required super.decimalFormat,
    required super.twoDigitZeroPaddedFormat,
  });

  /// 0 = Minggu, 1 = Senin.
  @override
  int get firstDayOfWeekIndex => 1;
}

class FinoraMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FinoraMaterialLocalizationsDelegate();

  static const FinoraMaterialLocalizationsDelegate delegate =
      FinoraMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      GlobalMaterialLocalizations.delegate.isSupported(locale);

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    // Delegate bawaan memuat data tanggal `intl` untuk semua locale.
    final base = await GlobalMaterialLocalizations.delegate.load(locale);
    if (locale.languageCode != 'id') return base;
    const name = 'id';
    return _MaterialLocalizationIdMonday(
        fullYearFormat: intl.DateFormat.y(name),
        compactDateFormat: intl.DateFormat.yMd(name),
        shortDateFormat: intl.DateFormat.yMMMd(name),
        mediumDateFormat: intl.DateFormat.MMMEd(name),
        longDateFormat: intl.DateFormat.yMMMMEEEEd(name),
        yearMonthFormat: intl.DateFormat.yMMMM(name),
        shortMonthDayFormat: intl.DateFormat.MMMd(name),
        decimalFormat: intl.NumberFormat.decimalPattern(name),
        twoDigitZeroPaddedFormat: intl.NumberFormat('00', name),
    );
  }

  @override
  bool shouldReload(FinoraMaterialLocalizationsDelegate old) => false;
}
