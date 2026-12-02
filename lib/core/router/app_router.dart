import 'package:material_ui/material_ui.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/settings/category_manager_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/statistics/statistics_screen.dart';
import '../../features/transactions/add_transaction_screen.dart';
import '../../features/transactions/transaction_detail_screen.dart';
import '../../widgets/page_route.dart';
import '../../widgets/states.dart';
import '../constants/app_routes.dart';

/// Pemetaan nama rute → halaman, dengan transisi FINORA.
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case AppRoutes.splash:
        return _fade(settings, (_) => const SplashScreen());
      case AppRoutes.onboarding:
        return _fade(settings, (_) => const OnboardingScreen());
      case AppRoutes.login:
        return _fade(settings, (_) => const LoginScreen());
      case AppRoutes.register:
        return FinoraPageRoute(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case AppRoutes.main:
        return _fade(settings, (_) => const MainShell());
      case AppRoutes.addTransaction:
        return FinoraPageRoute(
          settings: settings,
          fullscreenDialog: true,
          builder: (_) => AddTransactionScreen(
            args: args is AddTransactionArgs ? args : const AddTransactionArgs(),
          ),
        );
      case AppRoutes.transactionDetail:
        if (args is String) {
          return FinoraPageRoute(
            settings: settings,
            builder: (_) => TransactionDetailScreen(transactionId: args),
          );
        }
        return _notFound(settings);
      case AppRoutes.statistics:
        return FinoraPageRoute(
          settings: settings,
          builder: (_) => const StatisticsScreen(),
        );
      case AppRoutes.settings:
        return FinoraPageRoute(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        );
      case AppRoutes.editProfile:
        return FinoraPageRoute(
          settings: settings,
          builder: (_) => const EditProfileScreen(),
        );
      case AppRoutes.categories:
        return FinoraPageRoute(
          settings: settings,
          builder: (_) => const CategoryManagerScreen(),
        );
      default:
        return _notFound(settings);
    }
  }

  static Route<dynamic> _fade(RouteSettings settings, WidgetBuilder builder) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
  }

  static Route<dynamic> _notFound(RouteSettings settings) {
    return FinoraPageRoute(
      settings: settings,
      builder: (context) => Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.explore_off_outlined,
          title: 'Halaman tidak ditemukan',
          message: 'Rute "${settings.name}" tidak tersedia.',
          actionLabel: 'Kembali',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}
