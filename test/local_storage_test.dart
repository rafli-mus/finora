import 'package:finora/core/constants/app_strings.dart';
import 'package:finora/core/utils/date_utils.dart';
import 'package:finora/database/app_database.dart';
import 'package:finora/database/demo_data.dart';
import 'package:finora/models/app_settings.dart';
import 'package:finora/models/budget_model.dart';
import 'package:finora/models/category_model.dart';
import 'package:finora/models/transaction_type.dart';
import 'package:finora/repositories/local/local_budget_repository.dart';
import 'package:finora/repositories/local/local_category_repository.dart';
import 'package:finora/repositories/local/local_settings_repository.dart';
import 'package:finora/repositories/local/local_transaction_repository.dart';
import 'package:finora/repositories/local/local_user_repository.dart';
import 'package:finora/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers/fakes.dart';

/// Menguji lapisan penyimpanan SQLite sungguhan memakai sqflite FFI
/// (database di memori) pada mesin pengembang.
void main() {
  late Database db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await AppDatabase.open(
      clock: FixedClock(testNow),
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async => db.close());

  test('Database baru berisi kategori bawaan & akun demo', () async {
    final categories = await LocalCategoryRepository(db).getAll();
    expect(categories.where((c) => c.type == TransactionType.expense).length, 11);
    expect(categories.where((c) => c.type == TransactionType.income).length, 8);
    expect(categories.any((c) => c.name == 'Sedekah & Donasi'), isTrue);

    final user = await LocalUserRepository(db).findByEmail(AppStrings.demoEmail);
    expect(user, isNotNull);
    expect(user!.name, DemoData.demoUserName);

    final auth = AuthService(LocalUserRepository(db));
    final ok = await auth.login(AppStrings.demoEmail, AppStrings.demoPassword);
    expect(ok.isSuccess, isTrue);
    final wrong = await auth.login(AppStrings.demoEmail, 'salah123');
    expect(wrong.error, 'Kata sandi salah');
  });

  test('CRUD transaksi tersimpan di SQLite', () async {
    final repo = LocalTransactionRepository(db);
    final before = await repo.getAll(DemoData.demoUserId);
    expect(before, isNotEmpty);
    // Data demo tidak pernah melewati hari ini.
    expect(before.every((t) => !t.date.isAfter(DateUtilsId.dateOnly(testNow))), isTrue);

    final t = tx(
      id: 'trx_test',
      type: TransactionType.expense,
      amount: 12000,
      date: testNow,
      userId: DemoData.demoUserId,
      note: 'Beli kopi',
    );
    await repo.add(t);
    expect((await repo.getById('trx_test'))!.note, 'Beli kopi');

    await repo.update(t.copyWith(amount: 15000));
    expect((await repo.getById('trx_test'))!.amount, 15000);

    await repo.delete('trx_test');
    expect(await repo.getById('trx_test'), isNull);
    expect((await repo.getAll(DemoData.demoUserId)).length, before.length);
  });

  test('Anggaran & pengaturan tersimpan', () async {
    final budgets = LocalBudgetRepository(db);
    await budgets.upsert(const BudgetModel(
      id: 'b1',
      userId: DemoData.demoUserId,
      year: 2027,
      month: 1,
      categoryId: BudgetModel.totalKey,
      amount: 3000000,
    ));
    await budgets.upsert(const BudgetModel(
      id: 'b2',
      userId: DemoData.demoUserId,
      year: 2027,
      month: 1,
      categoryId: BudgetModel.totalKey,
      amount: 3500000,
    ));
    final jan = await budgets.getForMonth(DemoData.demoUserId, 2027, 1);
    expect(jan.length, 1);
    expect(jan.single.amount, 3500000);

    final settings = LocalSettingsRepository(db);
    await settings.set(AppSettings.kDarkMode, 'true');
    final restored = AppSettings.fromMap(await settings.getAll());
    expect(restored.isDarkMode, isTrue);
  });

  test('Menghapus kategori buatan memindahkan transaksinya ke Lainnya',
      () async {
    final categories = LocalCategoryRepository(db);
    const custom = CategoryModel(
      id: 'cat_arisan',
      name: 'Arisan',
      type: TransactionType.expense,
      iconKey: 'celebration',
      colorValue: 0xFF7C3AED,
      isDefault: false,
      sortOrder: 20,
    );
    await categories.add(custom);
    final repo = LocalTransactionRepository(db);
    await repo.add(tx(
      id: 'trx_arisan',
      type: TransactionType.expense,
      amount: 100000,
      date: testNow,
      categoryId: 'cat_arisan',
      userId: DemoData.demoUserId,
    ));

    await categories.delete('cat_arisan',
        fallbackCategoryId: CategoryModel.otherExpenseId);

    expect((await repo.getById('trx_arisan'))!.categoryId,
        CategoryModel.otherExpenseId);
    expect((await categories.getAll()).any((c) => c.id == 'cat_arisan'), isFalse);
  });
}
