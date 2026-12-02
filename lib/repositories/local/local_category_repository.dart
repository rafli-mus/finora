import 'package:sqflite/sqflite.dart';

import '../../database/database_schema.dart';
import '../../models/category_model.dart';
import '../category_repository.dart';

/// Implementasi [CategoryRepository] berbasis SQLite.
class LocalCategoryRepository implements CategoryRepository {
  LocalCategoryRepository(this._db);

  final Database _db;

  @override
  Future<List<CategoryModel>> getAll() async {
    final rows = await _db.query(
      DatabaseSchema.categories,
      orderBy: 'type ASC, sort_order ASC, name ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  @override
  Future<void> add(CategoryModel category) async {
    await _db.insert(DatabaseSchema.categories, category.toMap());
  }

  @override
  Future<void> update(CategoryModel category) async {
    await _db.update(
      DatabaseSchema.categories,
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  @override
  Future<void> delete(String id, {required String fallbackCategoryId}) async {
    await _db.transaction((txn) async {
      await txn.update(
        DatabaseSchema.transactions,
        {'category_id': fallbackCategoryId},
        where: 'category_id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        DatabaseSchema.budgets,
        where: 'category_id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        DatabaseSchema.categories,
        where: 'id = ? AND is_default = 0',
        whereArgs: [id],
      );
    });
  }
}
