import 'package:sqflite/sqflite.dart';

import '../../database/database_schema.dart';
import '../settings_repository.dart';

/// Implementasi [SettingsRepository] berbasis tabel SQLite `settings`.
class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._db);

  final Database _db;

  @override
  Future<Map<String, String>> getAll() async {
    final rows = await _db.query(DatabaseSchema.settings);
    return {
      for (final r in rows) r['key'] as String: r['value'] as String,
    };
  }

  @override
  Future<void> set(String key, String value) async {
    await _db.insert(
      DatabaseSchema.settings,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> remove(String key) async {
    await _db.delete(DatabaseSchema.settings,
        where: 'key = ?', whereArgs: [key]);
  }
}
