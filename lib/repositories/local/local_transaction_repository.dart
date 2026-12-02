import 'package:sqflite/sqflite.dart';

import '../../database/database_schema.dart';
import '../../models/transaction_model.dart';
import '../transaction_repository.dart';

/// Implementasi [TransactionRepository] berbasis SQLite.
class LocalTransactionRepository implements TransactionRepository {
  LocalTransactionRepository(this._db);

  final Database _db;

  static const String _table = DatabaseSchema.transactions;

  @override
  Future<List<TransactionModel>> getAll(String userId) async {
    final rows = await _db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  @override
  Future<TransactionModel?> getById(String id) async {
    final rows =
        await _db.query(_table, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : TransactionModel.fromMap(rows.first);
  }

  @override
  Future<void> add(TransactionModel transaction) async {
    await _db.insert(_table, transaction.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort);
  }

  @override
  Future<void> update(TransactionModel transaction) async {
    await _db.update(
      _table,
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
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
