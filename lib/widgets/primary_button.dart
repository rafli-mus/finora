import 'package:material_ui/material_ui.dart';

import '../core/constants/app_spacing.dart';
import 'animations/pressable_scale.dart';

/// Tombol utama FINORA dengan status loading & animasi tekan.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = PrimaryButtonVariant.filled,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final PrimaryButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final scheme = Theme.of(context).colorScheme;

    final Widget content = AnimatedSwitcher(
      duration: AppDurations.fast,
      child: isLoading
          ? SizedBox(
              key: const ValueKey('loading'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: variant == PrimaryButtonVariant.filled
                    ? scheme.onPrimary
                    : scheme.primary,
              ),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Flexible(
                  child: Text(label, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
    );

    final Widget button = switch (variant) {
      PrimaryButtonVariant.filled =>
        FilledButton(onPressed: enabled ? onPressed : null, child: content),
      PrimaryButtonVariant.outlined =>
        OutlinedButton(onPressed: enabled ? onPressed : null, child: content),
      PrimaryButtonVariant.danger => FilledButton(
          onPressed: enabled ? onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          child: content,
        ),
    };

    return Semantics(
      button: true,
      enabled: enabled,
      label: isLoading ? '$label, sedang diproses' : null,
      child: PressableScale(
        enabled: enabled,
        onTap: null,
        child: SizedBox(width: double.infinity, child: button),
      ),
    );
  }
}

enum PrimaryButtonVariant { filled, outlined, danger }
