import 'package:material_ui/material_ui.dart';

/// Palet warna resmi FINORA.
///
/// Warna utama mengikuti konsep desain Premium Minimalist Fintech:
/// Forest Green, Soft Green, dan Cream.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF123C32); // Forest Green
  static const Color secondary = Color(0xFFB9D7B0); // Soft Green
  static const Color background = Color(0xFFF7F8F3); // Cream
  static const Color surface = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF202A26);

  // Status
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);

  // Turunan untuk mode terang
  static const Color textMuted = Color(0xFF66736D);
  static const Color border = Color(0xFFE3E7DE);
  static const Color primarySoft = Color(0xFFE6EFE3);
  static const Color primaryLight = Color(0xFF1E5A4A);

  // Mode gelap
  static const Color darkBackground = Color(0xFF0F1513);
  static const Color darkSurface = Color(0xFF1A2220); // charcoal
  static const Color darkSurfaceHigh = Color(0xFF232D2A);
  static const Color darkText = Color(0xFFE9EEEA);
  static const Color darkTextMuted = Color(0xFF9DAAA4);
  static const Color darkBorder = Color(0xFF2E3A36);

  /// Hijau primer yang sedikit lebih terang agar kontras di mode gelap
  /// tetap nyaman, namun tetap satu keluarga dengan Forest Green.
  static const Color darkPrimary = Color(0xFF8FC7A7);

  // Status lembut (latar chip/badge)
  static const Color successSoft = Color(0xFFE3F5E9);
  static const Color warningSoft = Color(0xFFFEF3DC);
  static const Color errorSoft = Color(0xFFFDE4E4);

  /// Warna kategori yang bisa dipilih pengguna.
  static const List<Color> categoryPalette = [
    Color(0xFF123C32),
    Color(0xFF2F7D5B),
    Color(0xFF16A34A),
    Color(0xFF0E7490),
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFFDC2626),
    Color(0xFFEA580C),
    Color(0xFFF59E0B),
    Color(0xFFA16207),
    Color(0xFF64748B),
  ];

  /// Warna avatar profil.
  static const List<Color> avatarPalette = [
    Color(0xFF123C32),
    Color(0xFF2F7D5B),
    Color(0xFF0E7490),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFFEA580C),
  ];
}
