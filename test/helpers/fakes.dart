import 'package:finora/core/constants/default_categories.dart';
import 'package:finora/core/utils/date_utils.dart';
import 'package:finora/models/app_settings.dart';
import 'package:finora/models/budget_model.dart';
import 'package:finora/models/category_model.dart';
import 'package:finora/models/payment_method.dart';
import 'package:finora/models/transaction_model.dart';
import 'package:finora/models/transaction_type.dart';
import 'package:finora/models/user_profile.dart';
import 'package:finora/providers/core_providers.dart';
import 'package:finora/repositories/budget_repository.dart';
import 'package:finora/repositories/category_repository.dart';
import 'package:finora/repositories/settings_repository.dart';
import 'package:finora/repositories/transaction_repository.dart';
import 'package:finora/repositories/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Implementasi repository di memori untuk pengujian (tanpa SQLite).

class InMemoryTransactionRepository implements TransactionRepository {
  final Map<String, TransactionModel> items = {};

  @override
  Future<void> add(TransactionModel transaction) async {
    if (items.containsKey(transaction.id)) {
      throw StateError('Duplicate id ${transaction.id}');
    }
    items[transaction.id] = transaction;
  }

  @override
  Future<void> delete(String id) async {
    items.remove(id);
  }

  @override
  Future<void> deleteAllForUser(String userId) async {
    items.removeWhere((_, t) => t.userId == userId);
  }

  @override
  Future<List<TransactionModel>> getAll(String userId) async {
    final list = items.values.where((t) => t.userId == userId).toList()
      ..sort((a, b) {
        final c = b.date.compareTo(a.date);
        return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
      });
    return list;
  }

  @override
  Future<TransactionModel?> getById(String id) async => items[id];

  @override
  Future<void> update(TransactionModel transaction) async {
    items[transaction.id] = transaction;
  }
}

class InMemoryCategoryRepository implements CategoryRepository {
  InMemoryCategoryRepository() {
    for (final c in DefaultCategories.all) {
      items[c.id] = c;
    }
  }

  final Map<String, CategoryModel> items = {};

  @override
  Future<void> add(CategoryModel category) async {
    items[category.id] = category;
  }

  @override
  Future<void> delete(String id, {required String fallbackCategoryId}) async {
    items.remove(id);
  }

  @override
  Future<List<CategoryModel>> getAll() async => items.values.toList();

  @override
  Future<void> update(CategoryModel category) async {
    items[category.id] = category;
  }
}

class InMemoryBudgetRepository implements BudgetRepository {
  final Map<String, BudgetModel> items = {};

  @override
  Future<void> delete(String id) async {
    items.remove(id);
  }

  @override
  Future<void> deleteAllForUser(String userId) async {
    items.removeWhere((_, b) => b.userId == userId);
  }

  @override
  Future<List<BudgetModel>> getForMonth(String userId, int year, int month) async =>
      items.values
          .where((b) => b.userId == userId && b.year == year && b.month == month)
          .toList();

  @override
  Future<void> upsert(BudgetModel budget) async {
    items.removeWhere((_, b) =>
        b.userId == budget.userId &&
        b.year == budget.year &&
        b.month == budget.month &&
        b.categoryId == budget.categoryId);
    items[budget.id] = budget;
  }
}

class InMemorySettingsRepository implements SettingsRepository {
  final Map<String, String> values = {};

  @override
  Future<Map<String, String>> getAll() async => Map.of(values);

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }

  @override
  Future<void> set(String key, String value) async {
    values[key] = value;
  }
}

class InMemoryUserRepository implements UserRepository {
  final Map<String, UserProfile> items = {};

  @override
  Future<void> create(UserProfile user) async {
    items[user.id] = user;
  }

  @override
  Future<UserProfile?> findByEmail(String email) async {
    final e = email.trim().toLowerCase();
    for (final u in items.values) {
      if (u.email.toLowerCase() == e) return u;
    }
    return null;
  }

  @override
  Future<UserProfile?> findById(String id) async => items[id];

  @override
  Future<void> update(UserProfile user) async {
    items[user.id] = user;
  }
}

/// Pengguna contoh untuk pengujian.
final testUser = UserProfile(
  id: 'u1',
  name: 'Rizky Pratama',
  email: 'rizky@contoh.id',
  passwordHash: 'x',
  salt: 'y',
  occupation: UserOccupation.worker,
  avatarColor: 0xFF123C32,
  createdAt: DateTime(2026, 1, 1),
);

/// Jumat, 13 November 2026 pukul 12.00 WIB.
final testNow = DateTime(2026, 11, 13, 12);

/// Kumpulan fake + container Riverpod siap pakai.
class TestEnv {
  TestEnv({this.settings = const AppSettings(), UserProfile? user})
      : user = user ?? testUser;

  final AppSettings settings;
  final UserProfile user;

  final transactions = InMemoryTransactionRepository();
  final categories = InMemoryCategoryRepository();
  final budgets = InMemoryBudgetRepository();
  final settingsRepo = InMemorySettingsRepository();
  final users = InMemoryUserRepository();

  late final ProviderContainer container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(FixedClock(testNow)),
      initialSettingsProvider.overrideWithValue(settings),
      initialUserProvider.overrideWithValue(user),
      transactionRepositoryProvider.overrideWithValue(transactions),
      categoryRepositoryProvider.overrideWithValue(categories),
      budgetRepositoryProvider.overrideWithValue(budgets),
      settingsRepositoryProvider.overrideWithValue(settingsRepo),
      userRepositoryProvider.overrideWithValue(users),
    ],
  );

  void dispose() => container.dispose();
}

/// Membuat transaksi contoh.
TransactionModel tx({
  required String id,
  required TransactionType type,
  required int amount,
  required DateTime date,
  String categoryId = 'exp_makanan',
  String userId = 'u1',
  String note = '',
}) {
  return TransactionModel(
    id: id,
    userId: userId,
    type: type,
    amount: amount,
    categoryId: categoryId,
    paymentMethod: PaymentMethod.cash,
    date: DateUtilsId.dateOnly(date),
    note: note,
    createdAt: date,
    updatedAt: date,
  );
}
