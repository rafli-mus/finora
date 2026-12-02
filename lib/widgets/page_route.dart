import 'package:material_ui/material_ui.dart';

import '../core/constants/app_spacing.dart';

/// Transisi halaman FINORA: fade + geser lembut dari kanan.
class FinoraPageRoute<T> extends PageRouteBuilder<T> {
  FinoraPageRoute({
    required WidgetBuilder builder,
    super.settings,
    bool fullscreenDialog = false,
  }) : super(
          fullscreenDialog: fullscreenDialog,
          transitionDuration: AppDurations.medium,
          reverseTransitionDuration: AppDurations.medium,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final begin = fullscreenDialog
                ? const Offset(0, 0.06)
                : const Offset(0.06, 0);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(begin: begin, end: Offset.zero)
                    .animate(curved),
                child: child,
              ),
            );
          },
        );
}
