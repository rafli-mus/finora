import 'package:material_ui/material_ui.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';

/// Logo FINORA: ikon daun-dompet sederhana di kotak membulat.
class FinoraLogoMark extends StatelessWidget {
  const FinoraLogoMark({super.key, this.size = 56, this.inverted = false});

  final double size;

  /// `true` untuk versi terang di atas latar hijau.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final bg = inverted ? AppColors.secondary : AppColors.primary;
    final fg = inverted ? AppColors.primary : AppColors.secondary;
    return Semantics(
      label: 'Logo ${AppStrings.appName}',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: CustomPaint(painter: _LogoPainter(fg)),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Huruf "F" geometris.
    final stem = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.24, w * 0.13, h * 0.52),
      Radius.circular(w * 0.06),
    );
    final top = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.24, w * 0.40, h * 0.12),
      Radius.circular(w * 0.06),
    );
    final mid = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.44, w * 0.28, h * 0.11),
      Radius.circular(w * 0.055),
    );
    canvas
      ..drawRRect(stem, paint)
      ..drawRRect(top, paint)
      ..drawRRect(mid, paint);

    // Titik daun (pertumbuhan).
    final leaf = Path()
      ..moveTo(w * 0.62, h * 0.76)
      ..quadraticBezierTo(w * 0.62, h * 0.56, w * 0.78, h * 0.52)
      ..quadraticBezierTo(w * 0.80, h * 0.72, w * 0.62, h * 0.76)
      ..close();
    canvas.drawPath(leaf, paint);
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => oldDelegate.color != color;
}

/// Logo lengkap: ikon + tulisan "FINORA".
class FinoraLogo extends StatelessWidget {
  const FinoraLogo({super.key, this.size = 40, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FinoraLogoMark(size: size),
        SizedBox(width: size * 0.3),
        Text(
          AppStrings.appName,
          style: TextStyle(
            fontSize: size * 0.55,
            fontWeight: FontWeight.w700,
            letterSpacing: size * 0.04,
            color: color ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
