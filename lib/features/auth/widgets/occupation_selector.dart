import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../models/user_profile.dart';

/// Pilihan status pengguna: mahasiswa, pekerja, pelaku usaha, lainnya.
class OccupationSelector extends StatelessWidget {
  const OccupationSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final UserOccupation value;
  final ValueChanged<UserOccupation> onChanged;

  static IconData iconOf(UserOccupation o) => switch (o) {
        UserOccupation.student => Icons.school_outlined,
        UserOccupation.worker => Icons.work_outline,
        UserOccupation.business => Icons.storefront_outlined,
        UserOccupation.other => Icons.person_outline,
      };

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final o in UserOccupation.values)
          ChoiceChip(
            selected: value == o,
            onSelected: (_) => onChanged(o),
            avatar: Icon(iconOf(o), size: 18),
            label: Text(o.label),
          ),
      ],
    );
  }
}
