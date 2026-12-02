import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_palette.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/finora_logo.dart';
import '../../widgets/primary_button.dart';
import 'widgets/onboarding_illustration.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.body,
    required this.illustration,
  });

  final String title;
  final String body;
  final OnboardingIllustrationType illustration;
}

/// Tiga halaman perkenalan FINORA.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const List<_OnboardingPage> _pages = [
    _OnboardingPage(
      title: 'Catat Pemasukan & Pengeluaran',
      body: 'Dari uang saku, gaji, hasil usaha, sampai jajan di warung — '
          'semua tercatat rapi dalam Rupiah.',
      illustration: OnboardingIllustrationType.record,
    ),
    _OnboardingPage(
      title: 'Atur Anggaran Bulanan',
      body: 'Tentukan batas belanja per kategori dan dapatkan peringatan '
          'sebelum pengeluaran kebablasan.',
      illustration: OnboardingIllustrationType.budget,
    ),
    _OnboardingPage(
      title: 'Pantau Lewat Statistik',
      body: 'Lihat ke mana uangmu pergi setiap minggu, bulan, dan tahun — '
          'tunai, QRIS, maupun dompet digital.',
      illustration: OnboardingIllustrationType.statistics,
    ),
  ];

  bool get _isLast => _page == _pages.length - 1;

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.xs,
                0,
              ),
              child: Row(
                children: [
                  const FinoraLogo(size: 32),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: _isLast ? 0 : 1,
                    duration: AppDurations.fast,
                    child: TextButton(
                      onPressed: _isLast ? null : _finish,
                      child: const Text('Lewati'),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.page,
                      ),
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: constraints.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OnboardingIllustration(
                              type: page.illustration,
                              size: (constraints.maxHeight * 0.5)
                                  .clamp(180.0, 300.0),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            Text(
                              page.title,
                              textAlign: TextAlign.center,
                              style: context.text.headlineMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              page.body,
                              textAlign: TextAlign.center,
                              style: context.text.bodyLarge?.copyWith(
                                color: context.palette.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: AppDurations.medium,
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _page ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page
                                ? context.colors.primary
                                : context.palette.border,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: _isLast ? 'Mulai Sekarang' : 'Lanjut',
                    icon: _isLast ? null : Icons.arrow_forward_rounded,
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
