import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/stage_gate.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/finora_logo.dart';

/// Splash screen dengan animasi logo, lalu mengarahkan ke Onboarding,
/// Masuk, atau Beranda sesuai status pengguna.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _logoScale = Tween<double>(begin: 0.6, end: 1)
      .animate(CurvedAnimation(
          parent: _controller,
          curve: const Interval(0, 0.6, curve: Curves.easeOutBack)));
  late final Animation<double> _logoFade = CurvedAnimation(
      parent: _controller, curve: const Interval(0, 0.45, curve: Curves.easeOut));
  late final Animation<double> _textFade = CurvedAnimation(
      parent: _controller, curve: const Interval(0.4, 1, curve: Curves.easeOut));

  @override
  void initState() {
    super.initState();
    // versi web: tunggu demo terlihat di layar dulu (di portofolio demo dimuat lebih awal)
    waitForStage().then((_) {
      if (!mounted) return;
      _controller.forward();
      Future<void>.delayed(const Duration(milliseconds: 1700), _goNext);
    });
  }

  void _goNext() {
    if (!mounted) return;
    final settings = ref.read(settingsProvider);
    final user = ref.read(authProvider);
    final String route;
    if (!settings.onboardingDone) {
      route = AppRoutes.onboarding;
    } else if (user == null) {
      route = AppRoutes.login;
    } else {
      route = AppRoutes.main;
    }
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: const _Glow(size: 260),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: const _Glow(size: 300),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: const FinoraLogoMark(size: 96, inverted: true),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FadeTransition(
                  opacity: _textFade,
                  child: Column(
                    children: [
                      Text(
                        AppStrings.appName,
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: Colors.white,
                              letterSpacing: 6,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        AppStrings.taglineEn,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.secondary,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: FadeTransition(
                  opacity: _textFade,
                  child: Text(
                    'Catat keuangan harian dengan mudah',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.secondary.withValues(alpha: 0.08),
      ),
    );
  }
}
