import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/app_input_field.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/primary_button.dart';

Future<void> showChangePasswordSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _ChangePasswordSheet(),
  );
}

class _ChangePasswordSheet extends ConsumerStatefulWidget {
  const _ChangePasswordSheet();

  @override
  ConsumerState<_ChangePasswordSheet> createState() =>
      _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final error = await ref
        .read(authProvider.notifier)
        .changePassword(_old.text, _new.text);
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showAppSnackBar(context, error, type: FeedbackType.error);
      return;
    }
    showAppSnackBar(context, 'Kata sandi berhasil diperbarui');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ubah kata sandi', style: context.text.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              AppInputField(
                label: 'Kata sandi lama',
                controller: _old,
                obscureText: true,
                prefixIcon: Icons.lock_outline_rounded,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Kata sandi lama wajib diisi' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              AppInputField(
                label: 'Kata sandi baru',
                controller: _new,
                obscureText: true,
                prefixIcon: Icons.lock_reset_rounded,
                validator: Validators.password,
              ),
              const SizedBox(height: AppSpacing.md),
              AppInputField(
                label: 'Ulangi kata sandi baru',
                controller: _confirm,
                obscureText: true,
                prefixIcon: Icons.lock_reset_rounded,
                validator: (v) => Validators.confirmPassword(v, _new.text),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: 'Simpan Kata Sandi',
                isLoading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
