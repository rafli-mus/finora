import 'package:material_ui/material_ui.dart';

/// Tipografi FINORA berbasis font Inter.
///
/// Heading memakai Bold/SemiBold, body & caption memakai Regular.
abstract final class AppTextStyles {
  static const String fontFamily = 'Inter';

  static TextTheme textTheme(Color text, Color muted) {
    return TextTheme(
      displayLarge: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, height: 1.15, letterSpacing: -1.0, color: text),
      displayMedium: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, height: 1.15, letterSpacing: -0.8, color: text),
      displaySmall: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.6, color: text),
      headlineLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.5, color: text),
      headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25, letterSpacing: -0.4, color: text),
      headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: -0.3, color: text),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: -0.2, color: text),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.35, color: text),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.35, color: text),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5, color: text),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.45, color: text),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.4, color: muted),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.2, color: text),
      labelMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 1.2, color: text),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, height: 1.2, letterSpacing: 0.2, color: muted),
    );
  }

  /// Gaya angka nominal: angka tabular agar digit sejajar.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];
}
