import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../widgets/animations/pressable_scale.dart';

/// Aksi cepat di Beranda.
class QuickActions extends StatelessWidget {
  const QuickActions({
    super.key,
    required this.onAddIncome,
    required this.onAddExpense,
    required this.onStatistics,
    required this.onBudget,
  });

  final VoidCallback onAddIncome;
  final VoidCallback onAddExpense;
  final VoidCallback onStatistics;
  final VoidCallback onBudget;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Action(
            icon: Icons.add_card_rounded,
            label: 'Pemasukan',
            onTap: onAddIncome,
          ),
        ),
        Expanded(
          child: _Action(
            icon: Icons.shopping_bag_outlined,
            label: 'Pengeluaran',
            onTap: onAddExpense,
          ),
        ),
        Expanded(
          child: _Action(
            icon: Icons.bar_chart_rounded,
            label: 'Statistik',
            onTap: onStatistics,
          ),
        ),
        Expanded(
          child: _Action(
            icon: Icons.pie_chart_outline_rounded,
            label: 'Anggaran',
            onTap: onBudget,
          ),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: PressableScale(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
          child: Column(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: context.palette.border),
                ),
                child: Icon(icon, color: context.colors.primary),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
