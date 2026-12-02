import 'package:sqflite/sqflite.dart';

import '../../database/database_schema.dart';
import '../../models/budget_model.dart';
import '../budget_repository.dart';

/// Implementasi [BudgetRepository] berbasis SQLite.
class LocalBudgetRepository implements BudgetRepository {
  LocalBudgetRepository(this._db);

  final Database _db;

  static const String _table = DatabaseSchema.budgets;

  @override
  Future<List<BudgetModel>> getForMonth(String userId, int year, int month) async {
    final rows = await _db.query(
      _table,
      where: 'user_id = ? AND year = ? AND month = ?',
      whereArgs: [userId, year, month],
    );
    return rows.map(BudgetModel.fromMap).toList();
  }

  @override
  Future<void> upsert(BudgetModel budget) async {
    await _db.transaction((txn) async {
      // Hapus entri lama dengan kunci unik yang sama (id bisa berbeda).
      await txn.delete(
        _table,
        where: 'user_id = ? AND year = ? AND month = ? AND category_id = ?',
        whereArgs: [budget.userId, budget.year, budget.month, budget.categoryId],
      );
      await txn.insert(_table, budget.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  @override
  Future<void> delete(String id) async {
    await _db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> deleteAllForUser(String userId) async {
    await _db.delete(_table, where: 'user_id = ?', whereArgs: [userId]);
  }
}
