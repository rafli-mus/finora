import 'package:sqflite/sqflite.dart';

import '../../database/database_schema.dart';
import '../../models/user_profile.dart';
import '../user_repository.dart';

/// Implementasi [UserRepository] berbasis SQLite.
class LocalUserRepository implements UserRepository {
  LocalUserRepository(this._db);

  final Database _db;

  static const String _table = DatabaseSchema.users;

  @override
  Future<UserProfile?> findById(String id) async {
    final rows =
        await _db.query(_table, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : UserProfile.fromMap(rows.first);
  }

  @override
  Future<UserProfile?> findByEmail(String email) async {
    final rows = await _db.query(
      _table,
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : UserProfile.fromMap(rows.first);
  }

  @override
  Future<void> create(UserProfile user) async {
    await _db.insert(_table, user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort);
  }

  @override
  Future<void> update(UserProfile user) async {
    await _db.update(_table, user.toMap(),
        where: 'id = ?', whereArgs: [user.id]);
  }
}
