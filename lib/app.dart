import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_routes.dart';
import 'core/constants/app_strings.dart';
import 'core/l10n/finora_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/settings_provider.dart';

/// Root aplikasi FINORA.
class FinoraApp extends ConsumerWidget {
  const FinoraApp({super.key});

  static const Locale indonesian = Locale('id', 'ID');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(settingsProvider.select((s) => s.isDarkMode));

    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: const Duration(milliseconds: 350),
      themeAnimationCurve: Curves.easeOutCubic,
      locale: indonesian,
      supportedLocales: const [indonesian, Locale('en')],
      localizationsDelegates: const [
        FinoraMaterialLocalizationsDelegate.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) {
        // Hormati ukuran teks pengguna, namun batasi agar layout tidak rusak.
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.3,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
