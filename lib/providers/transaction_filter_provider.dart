import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/date_utils.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/transaction_type.dart';
import 'category_provider.dart';
import 'transaction_provider.dart';

/// Kriteria pencarian & filter di halaman Transaksi.
class TransactionFilter {
  const TransactionFilter({
    this.query = '',
    this.type,
    this.categoryIds = const {},
    this.start,
    this.endInclusive,
  });

  final String query;
  final TransactionType? type;
  final Set<String> categoryIds;
  final DateTime? start;
  final DateTime? endInclusive;

  bool get hasDateRange => start != null && endInclusive != null;

  /// Jumlah filter lanjutan aktif (kategori & tanggal) untuk badge.
  int get advancedCount =>
      (categoryIds.isNotEmpty ? 1 : 0) + (hasDateRange ? 1 : 0);

  bool get isActive =>
      query.trim().isNotEmpty || type != null || advancedCount > 0;

  TransactionFilter copyWith({
    String? query,
    TransactionType? type,
    bool clearType = false,
    Set<String>? categoryIds,
    DateTime? start,
    DateTime? endInclusive,
    bool clearDates = false,
  }) {
    return TransactionFilter(
      query: query ?? this.query,
      type: clearType ? null : (type ?? this.type),
      categoryIds: categoryIds ?? this.categoryIds,
      start: clearDates ? null : (start ?? this.start),
      endInclusive: clearDates ? null : (endInclusive ?? this.endInclusive),
    );
  }

  /// Menerapkan filter ke [list]. [categories] dipakai agar pencarian
  /// juga cocok dengan nama kategori.
  List<TransactionModel> apply(
    List<TransactionModel> list,
    Map<String, CategoryModel> categories,
  ) {
    final q = query.trim().toLowerCase();
    return list.where((t) {
      if (type != null && t.type != type) return false;
      if (categoryIds.isNotEmpty && !categoryIds.contains(t.categoryId)) {
        return false;
      }
      if (hasDateRange) {
        final end = DateTime(
            endInclusive!.year, endInclusive!.month, endInclusive!.day + 1);
        if (!DateUtilsId.inRange(t.date, DateUtilsId.dateOnly(start!), end)) {
          return false;
        }
      }
      if (q.isNotEmpty) {
        final categoryName = categories[t.categoryId]?.name.toLowerCase() ?? '';
        final amountText = t.amount.toString();
        final digitsQuery = q.replaceAll(RegExp(r'[^0-9]'), '');
        final matches = t.note.toLowerCase().contains(q) ||
            categoryName.contains(q) ||
            t.paymentMethod.label.toLowerCase().contains(q) ||
            (digitsQuery.isNotEmpty && amountText.contains(digitsQuery));
        if (!matches) return false;
      }
      return true;
    }).toList();
  }
}

final transactionFilterProvider =
    NotifierProvider<TransactionFilterNotifier, TransactionFilter>(
  TransactionFilterNotifier.new,
);

class TransactionFilterNotifier extends Notifier<TransactionFilter> {
  @override
  TransactionFilter build() => const TransactionFilter();

  void setQuery(String query) => state = state.copyWith(query: query);

  void setType(TransactionType? type) => state = type == null
      ? state.copyWith(clearType: true)
      : state.copyWith(type: type);

  void setCategories(Set<String> ids) =>
      state = state.copyWith(categoryIds: ids);

  void setDateRange(DateTime? start, DateTime? endInclusive) =>
      state = (start == null || endInclusive == null)
          ? state.copyWith(clearDates: true)
          : state.copyWith(start: start, endInclusive: endInclusive);

  void showCategory(String categoryId) => state = TransactionFilter(
        categoryIds: {categoryId},
      );

  void reset() => state = const TransactionFilter();
}

/// Transaksi yang sudah difilter.
final filteredTransactionsProvider =
    Provider<AsyncValue<List<TransactionModel>>>((ref) {
  final filter = ref.watch(transactionFilterProvider);
  final categories = ref.watch(categoryMapProvider);
  return ref
      .watch(transactionsProvider)
      .whenData((list) => filter.apply(list, categories));
});

/// Kelompok transaksi per tanggal.
class TransactionGroup {
  const TransactionGroup({
    required this.date,
    required this.items,
    required this.net,
  });

  final DateTime date;
  final List<TransactionModel> items;
  final int net;
}

/// Mengelompokkan transaksi berdasarkan tanggal (urutan dipertahankan).
List<TransactionGroup> groupByDate(List<TransactionModel> list) {
  final groups = <TransactionGroup>[];
  DateTime? current;
  var items = <TransactionModel>[];
  var net = 0;

  void flush() {
    if (current != null && items.isNotEmpty) {
      groups.add(TransactionGroup(date: current!, items: items, net: net));
    }
  }

  for (final t in list) {
    if (current == null || !DateUtilsId.isSameDay(current!, t.date)) {
      flush();
      current = DateUtilsId.dateOnly(t.date);
      items = <TransactionModel>[];
      net = 0;
    }
    items.add(t);
    net += t.signedAmount;
  }
  flush();
  return groups;
}
