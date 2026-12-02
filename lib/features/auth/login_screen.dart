import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_input_field.dart';
import '../../widgets/feedback.dart';
import '../../widgets/finora_logo.dart';
import '../../widgets/primary_button.dart';
import 'widgets/auth_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _demoLoading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit({bool demo = false}) async {
    FocusScope.of(context).unfocus();
    if (!demo && !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _error = null;
      if (demo) {
        _demoLoading = true;
      } else {
        _loading = true;
      }
    });
    final error = await ref.read(authProvider.notifier).login(
          demo ? AppStrings.demoEmail : _email.text.trim(),
          demo ? AppStrings.demoPassword : _password.text,
        );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _demoLoading = false;
      _error = error;
    });
    if (error == null) {
      TextInput.finishAutofillContext();
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
    } else {
      showAppSnackBar(context, error, type: FeedbackType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _loading || _demoLoading;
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
              const SizedBox(height: AppSpacing.xxl),
              Text('Selamat datang kembali 👋', style: context.text.headlineMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Masuk untuk melanjutkan catatan keuanganmu.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.palette.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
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
              AppInputField(
                label: AppStrings.password,
                controller: _password,
                hint: 'Minimal 8 karakter',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Kata sandi wajib diisi' : null,
                onFieldSubmitted: (_) => _submit(),
                suffix: IconButton(
                  tooltip: _obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _error!,
                  style: context.text.bodySmall?.copyWith(
                    color: context.palette.danger,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: AppStrings.login,
                isLoading: _loading,
                onPressed: busy ? null : () => _submit(),
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: AppStrings.tryDemo,
                icon: Icons.play_circle_outline_rounded,
                variant: PrimaryButtonVariant.outlined,
                isLoading: _demoLoading,
                onPressed: busy ? null : () => _submit(demo: true),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Akun demo: ${AppStrings.demoEmail} • ${AppStrings.demoPassword}\n'
                '${AppStrings.demoDataNotice}',
                textAlign: TextAlign.center,
                style: context.text.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Belum punya akun?', style: context.text.bodyMedium),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.register),
                    child: const Text(AppStrings.register),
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
