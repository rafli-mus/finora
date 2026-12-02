import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/validators.dart';
import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_input_field.dart';
import '../../widgets/feedback.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/user_avatar.dart';
import '../auth/widgets/occupation_selector.dart';

/// Ubah nama, status, dan warna avatar.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final UserProfile? _initial = ref.read(authProvider);
  late final TextEditingController _name =
      TextEditingController(text: _initial?.name ?? '');
  late final TextEditingController _email =
      TextEditingController(text: _initial?.email ?? '');
  late UserOccupation _occupation = _initial?.occupation ?? UserOccupation.other;
  late int _avatarColor =
      _initial?.avatarColor ?? AppColors.avatarPalette.first.toARGB32();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    await ref.read(authProvider.notifier).updateProfile(
          name: _name.text,
          occupation: _occupation,
          avatarColor: _avatarColor,
        );
    if (!mounted) return;
    showAppSnackBar(context, 'Profil berhasil diperbarui');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final preview = user == null
        ? null
        : user.copyWith(
            name: _name.text.trim().isEmpty ? user.name : _name.text,
            avatarColor: _avatarColor,
          );

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.editProfile)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Center(child: UserAvatar(user: preview, size: 96)),
            const SizedBox(height: AppSpacing.md),
            Text('Warna avatar', style: context.text.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final c in AppColors.avatarPalette)
                  Semantics(
                    button: true,
                    selected: c.toARGB32() == _avatarColor,
                    label: 'Pilih warna avatar',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _avatarColor = c.toARGB32()),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: c.toARGB32() == _avatarColor
                                ? context.colors.onSurface
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: c.toARGB32() == _avatarColor
                            ? const Icon(Icons.check_rounded, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppInputField(
              label: AppStrings.fullName,
              controller: _name,
              prefixIcon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
              validator: Validators.name,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            AppInputField(
              label: AppStrings.email,
              controller: _email,
              prefixIcon: Icons.mail_outline_rounded,
              enabled: false,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Email digunakan untuk masuk dan tidak dapat diubah.',
              style: context.text.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Status', style: context.text.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            OccupationSelector(
              value: _occupation,
              onChanged: (v) => setState(() => _occupation = v),
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: AppStrings.saveChanges,
              isLoading: _saving,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
