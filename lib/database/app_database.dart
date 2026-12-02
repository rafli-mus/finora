import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/default_categories.dart';
import '../core/utils/date_utils.dart';
import '../core/utils/password_hasher.dart';
import '../models/user_profile.dart';
import 'database_schema.dart';
import 'demo_data.dart';

/// Membuka dan menginisialisasi database SQLite FINORA.
class AppDatabase {
  AppDatabase._();

  /// Membuka database di folder bawaan aplikasi. Saat pertama kali dibuat,
  /// tabel, kategori bawaan, dan akun demo akan diisi otomatis.
  ///
  /// [factory] dan [path] dapat diganti saat pengujian, misalnya memakai
  /// `databaseFactoryFfi` dan `inMemoryDatabasePath`.
  static Future<Database> open({
    Clock clock = const JakartaClock(),
    DatabaseFactory? factory,
    String? path,
    bool seedDemo = true,
  }) async {
    final dbPath =
        path ?? p.join(await getDatabasesPath(), DatabaseSchema.databaseName);
    final options = OpenDatabaseOptions(
      version: DatabaseSchema.version,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        final batch = db.batch();
        for (final sql in DatabaseSchema.createStatements) {
          batch.execute(sql);
        }
        await batch.commit(noResult: true);
        await seedCategories(db);
        if (seedDemo) await seedDemoAccount(db, clock.now());
      },
      // Tempat migrasi skema di versi berikutnya.
      onUpgrade: (db, oldVersion, newVersion) async {},
    );
    return (factory ?? databaseFactory).openDatabase(dbPath, options: options);
  }

  /// Mengisi kategori bawaan (aman dipanggil berulang).
  static Future<void> seedCategories(DatabaseExecutor db) async {
    final batch = db.batch();
    for (final c in DefaultCategories.all) {
      batch.insert(
        DatabaseSchema.categories,
        c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Membuat akun demo "Nadia Putri" beserta transaksi & anggaran contoh.
  static Future<void> seedDemoAccount(DatabaseExecutor db, DateTime now) async {
    final salt = PasswordHasher.generateSalt();
    final user = UserProfile(
      id: DemoData.demoUserId,
      name: DemoData.demoUserName,
      email: AppStrings.demoEmail,
      passwordHash: PasswordHasher.hash(AppStrings.demoPassword, salt),
      salt: salt,
      occupation: UserOccupation.student,
      avatarColor: AppColors.avatarPalette.first.toARGB32(),
      createdAt: now,
    );
    await db.insert(
      DatabaseSchema.users,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await seedDemoData(db, user.id, DateUtilsId.dateOnly(now));
  }

  /// Mengisi transaksi & anggaran demo untuk [userId].
  static Future<void> seedDemoData(
    DatabaseExecutor db,
    String userId,
    DateTime today,
  ) async {
    final batch = db.batch();
    for (final t in DemoData.transactions(userId: userId, today: today)) {
      final map = t.toMap();
      if (userId != DemoData.demoUserId) {
        map['id'] = '${t.id}_$userId';
      }
      batch.insert(DatabaseSchema.transactions, map,
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final b in DemoData.budgets(userId: userId, today: today)) {
      final map = b.toMap();
      map['id'] = '${b.id}_$userId';
      batch.insert(DatabaseSchema.budgets, map,
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }
}
