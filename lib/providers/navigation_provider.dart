import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Indeks tab aktif pada bottom navigation.
///
/// 0 = Beranda, 1 = Transaksi, 2 = Anggaran, 3 = Profil.
final mainTabProvider = NotifierProvider<MainTabNotifier, int>(MainTabNotifier.new);

class MainTabNotifier extends Notifier<int> {
  static const int home = 0;
  static const int transactions = 1;
  static const int budget = 2;
  static const int profile = 3;

  @override
  int build() => home;

  void select(int index) => state = index;
}
