import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

/// Warna semantik tambahan FINORA yang tidak tersedia di [ColorScheme].
/// Diakses lewat `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.textMuted,
    required this.border,
    required this.success,
    required this.successText,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.brandSoft,
    required this.cardShadow,
    required this.heroStart,
    required this.heroEnd,
  });

  final Color textMuted;
  final Color border;
  final Color success;

  /// Hijau yang sedikit lebih gelap khusus teks nominal (kontras ≥ 4,5:1).
  final Color successText;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;

  /// Latar lembut hijau untuk ikon & chip.
  final Color brandSoft;
  final Color cardShadow;

  /// Gradasi kartu saldo.
  final Color heroStart;
  final Color heroEnd;

  static const AppPalette light = AppPalette(
    textMuted: AppColors.textMuted,
    border: AppColors.border,
    success: AppColors.success,
    successText: Color(0xFF15803D),
    successSoft: AppColors.successSoft,
    warning: AppColors.warning,
    warningSoft: AppColors.warningSoft,
    danger: AppColors.error,
    dangerSoft: AppColors.errorSoft,
    brandSoft: AppColors.primarySoft,
    cardShadow: Color(0x0F123C32),
    heroStart: AppColors.primary,
    heroEnd: AppColors.primaryLight,
  );

  static const AppPalette dark = AppPalette(
    textMuted: AppColors.darkTextMuted,
    border: AppColors.darkBorder,
    success: Color(0xFF4ADE80),
    successText: Color(0xFF4ADE80),
    successSoft: Color(0xFF143323),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0xFF3A2E10),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF3B1717),
    brandSoft: Color(0xFF1F3A31),
    cardShadow: Color(0x33000000),
    heroStart: AppColors.primary,
    heroEnd: Color(0xFF0B2A22),
  );

  @override
  AppPalette copyWith({
    Color? textMuted,
    Color? border,
    Color? success,
    Color? successText,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
    Color? brandSoft,
    Color? cardShadow,
    Color? heroStart,
    Color? heroEnd,
  }) {
    return AppPalette(
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      success: success ?? this.success,
      successText: successText ?? this.successText,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      brandSoft: brandSoft ?? this.brandSoft,
      cardShadow: cardShadow ?? this.cardShadow,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

extension ThemeContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
