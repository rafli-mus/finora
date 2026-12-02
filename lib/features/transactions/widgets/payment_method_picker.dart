import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../models/payment_method.dart';

/// Ikon untuk metode pembayaran.
IconData paymentMethodIcon(PaymentMethod m) => switch (m.group) {
      'cash' => Icons.payments_outlined,
      'bank' => Icons.account_balance_outlined,
      'qr' => Icons.qr_code_2_rounded,
      'ewallet' => Icons.account_balance_wallet_outlined,
      'card' => Icons.credit_card_rounded,
      _ => Icons.payments_outlined,
    };

/// Pilihan metode pembayaran (hanya untuk pencatatan).
class PaymentMethodPicker extends StatelessWidget {
  const PaymentMethodPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final m in PaymentMethod.values)
          ChoiceChip(
            selected: m == selected,
            onSelected: (_) => onSelected(m),
            avatar: Icon(paymentMethodIcon(m), size: 18),
            label: Text(m.label),
          ),
      ],
    );
  }
}
