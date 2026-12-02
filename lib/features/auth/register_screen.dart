import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/validators.dart';
import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_input_field.dart';
import '../../widgets/feedback.dart';
import '../../widgets/finora_logo.dart';
import '../../widgets/primary_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/occupation_selector.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  UserOccupation _occupation = UserOccupation.student;
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    final error = await ref.read(authProvider.notifier).register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          occupation: _occupation,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      showAppSnackBar(context, error, type: FeedbackType.error);
      return;
    }
    TextInput.finishAutofillContext();
    showAppSnackBar(context, 'Akun berhasil dibuat. Selamat datang!');
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: FinoraLogo(size: 36),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Buat akun baru', style: context.text.headlineMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Data tersimpan aman di perangkatmu, tanpa perlu internet.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.palette.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppInputField(
                label: AppStrings.fullName,
                controller: _name,
                hint: 'Contoh: Rizky Pratama',
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: Validators.name,
              ),
              const SizedBox(height: AppSpacing.md),
              AppInputField(
                label: AppStrings.email,
                controller: _email,
                hint: 'nama@email.com',
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Status', style: context.text.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              OccupationSelector(
                value: _occupation,
                onChanged: (v) => setState(() => _occupation = v),
              ),
              const SizedBox(height: AppSpacing.md),
              AppInputField(
                label: AppStrings.password,
                controller: _password,
                hint: 'Minimal 8 karakter',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscure,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
                suffix: IconButton(
                  tooltip:
                      _obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppInputField(
                label: AppStrings.confirmPassword,
                controller: _confirm,
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                validator: (v) => Validators.confirmPassword(v, _password.text),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: AppStrings.register,
                isLoading: _loading,
                onPressed: _loading ? null : _submit,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Sudah punya akun?', style: context.text.bodyMedium),
                  TextButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.login),
                    child: const Text(AppStrings.login),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
