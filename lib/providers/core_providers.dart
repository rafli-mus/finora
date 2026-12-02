import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../core/utils/date_utils.dart';
import '../models/app_settings.dart';
import '../models/user_profile.dart';
import '../repositories/budget_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/local/local_budget_repository.dart';
import '../repositories/local/local_category_repository.dart';
import '../repositories/local/local_settings_repository.dart';
import '../repositories/local/local_transaction_repository.dart';
import '../repositories/local/local_user_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';

/// Database SQLite yang sudah dibuka di `main()`.
///
/// Wajib di-*override* lewat `ProviderScope(overrides: ...)`.
final databaseProvider = Provider<Database>(
  (ref) => throw UnimplementedError('databaseProvider belum di-override'),
);

/// Sumber waktu (Asia/Jakarta). Dapat diganti [FixedClock] saat pengujian.
final clockProvider = Provider<Clock>((ref) => const JakartaClock());

/// Pengaturan awal yang dibaca sebelum aplikasi tampil (tanpa kedipan tema).
final initialSettingsProvider =
    Provider<AppSettings>((ref) => const AppSettings());

/// Pengguna yang sesinya masih aktif saat aplikasi dibuka.
final initialUserProvider = Provider<UserProfile?>((ref) => null);

// Repositori — implementasi lokal. Ganti di sini untuk beralih ke API.
final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => LocalTransactionRepository(ref.watch(databaseProvider)),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => LocalCategoryRepository(ref.watch(databaseProvider)),
);

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => LocalBudgetRepository(ref.watch(databaseProvider)),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => LocalUserRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(ref.watch(databaseProvider)),
);

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(
    ref.watch(userRepositoryProvider),
    now: ref.watch(clockProvider).now,
  ),
);
