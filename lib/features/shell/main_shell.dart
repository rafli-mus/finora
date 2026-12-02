import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/navigation_provider.dart';
import '../../widgets/finora_bottom_nav.dart';
import '../budget/budget_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../profile/profile_screen.dart';
import '../transactions/add_transaction_screen.dart';
import '../transactions/transactions_screen.dart';

/// Kerangka utama setelah masuk: 4 tab + tombol tambah transaksi.
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const List<Widget> _tabs = [
    DashboardScreen(),
    TransactionsScreen(),
    BudgetScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(mainTabProvider);
    final showFab = index != MainTabNotifier.profile;

    return PopScope(
      // Tombol kembali Android: kembali ke Beranda sebelum keluar aplikasi.
      canPop: index == MainTabNotifier.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(mainTabProvider.notifier).select(MainTabNotifier.home);
      },
      child: Scaffold(
        body: IndexedStack(index: index, children: _tabs),
        floatingActionButton: AnimatedScale(
          scale: showFab ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: FloatingActionButton(
            heroTag: 'add-transaction',
            tooltip: AppStrings.addTransaction,
            onPressed: showFab
                ? () => Navigator.of(context).pushNamed(
                      AppRoutes.addTransaction,
                      arguments: const AddTransactionArgs(),
                    )
                : null,
            child: const Icon(Icons.add_rounded, size: 28),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: FinoraBottomNav(
          currentIndex: index,
          onSelected: (i) => ref.read(mainTabProvider.notifier).select(i),
        ),
      ),
    );
  }
}
