import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_palette.dart';

enum FeedbackType { success, warning, error, info }

/// Menampilkan snackbar umpan balik bergaya FINORA.
void showAppSnackBar(
  BuildContext context,
  String message, {
  FeedbackType type = FeedbackType.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final palette = context.palette;
  final (IconData icon, Color color) = switch (type) {
    FeedbackType.success => (Icons.check_circle_rounded, palette.success),
    FeedbackType.warning => (Icons.warning_amber_rounded, palette.warning),
    FeedbackType.error => (Icons.error_rounded, palette.danger),
    FeedbackType.info => (Icons.info_rounded, context.colors.secondary),
  };
  if (type == FeedbackType.success) {
    HapticFeedback.lightImpact();
  } else if (type != FeedbackType.info) {
    HapticFeedback.mediumImpact();
  }
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 3),
      content: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(message)),
        ],
      ),
      action: actionLabel != null && onAction != null
          ? SnackBarAction(label: actionLabel, onPressed: onAction)
          : null,
    ),
  );
}

/// Dialog konfirmasi. Mengembalikan `true` jika pengguna menyetujui.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = AppStrings.delete,
  String cancelLabel = AppStrings.cancel,
  bool destructive = true,
  IconData icon = Icons.delete_outline_rounded,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final palette = context.palette;
      final accent = destructive ? palette.danger : context.colors.primary;
      final accentSoft = destructive ? palette.dangerSoft : palette.brandSoft;
      return AlertDialog(
        icon: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: accentSoft, shape: BoxShape.circle),
          child: Icon(icon, color: accent),
        ),
        title: Text(title, textAlign: TextAlign.center),
        content: Text(message, textAlign: TextAlign.center),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(cancelLabel),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: accent,
                    foregroundColor:
                        destructive ? Colors.white : context.colors.onPrimary,
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(confirmLabel),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
  return result ?? false;
}
