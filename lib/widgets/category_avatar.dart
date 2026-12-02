import 'package:material_ui/material_ui.dart';

import '../core/constants/app_spacing.dart';
import '../core/constants/category_icons.dart';
import '../core/theme/app_palette.dart';
import '../models/category_model.dart';

/// Ikon kategori dalam kotak membulat dengan warna kategori.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.category,
    this.size = 44,
  });

  final CategoryModel? category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = category == null
        ? context.palette.textMuted
        : Color(category!.colorValue);
    final isDark = context.isDark;
    final displayColor =
        isDark ? Color.lerp(color, Colors.white, 0.35)! : color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(
        CategoryIcons.of(category?.iconKey ?? CategoryIcons.fallbackKey),
        size: size * 0.5,
        color: displayColor,
        semanticLabel: category?.name ?? 'Kategori',
      ),
    );
  }
}
