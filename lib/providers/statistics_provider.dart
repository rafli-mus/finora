import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/statistics_service.dart';
import 'core_providers.dart';
import 'transaction_provider.dart';

/// Periode statistik yang sedang dipilih.
final statsPeriodProvider =
    NotifierProvider<StatsPeriodNotifier, StatsPeriod>(StatsPeriodNotifier.new);

class StatsPeriodNotifier extends Notifier<StatsPeriod> {
  @override
  StatsPeriod build() => StatsPeriod.containing(
        StatsPeriodType.monthly,
        ref.watch(clockProvider).today(),
      );

  void setType(StatsPeriodType type) {
    if (type == state.type) return;
    state = StatsPeriod.containing(type, ref.read(clockProvider).today());
  }

  void previous() => state = state.shift(-1);

  void next() {
    final candidate = state.shift(1);
    // Tidak perlu melihat periode di masa depan.
    if (candidate.start.isAfter(ref.read(clockProvider).today())) return;
    state = candidate;
  }

  bool get canGoNext =>
      !state.shift(1).start.isAfter(ref.read(clockProvider).today());
}

/// Hasil statistik untuk periode terpilih (diperbarui otomatis saat
/// transaksi berubah).
final statisticsProvider = Provider<AsyncValue<StatisticsResult>>((ref) {
  final period = ref.watch(statsPeriodProvider);
  final today = ref.watch(clockProvider).today();
  return ref.watch(transactionsProvider).whenData(
        (list) => StatisticsService.compute(list, period, today: today),
      );
});
