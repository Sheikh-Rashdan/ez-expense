import 'package:ez_expense/database/database_manager.dart';
import 'package:ez_expense/models/category.dart';
import 'package:sqflite/sqflite.dart';

class CategoryDatabaseHelper {
  static final String _tableName = DatabaseManager.categoryTableName;

  static void addCategory(Category category) async {
    final Database db = await DatabaseManager.instance.database;
    await db.insert(_tableName, category.toJson());
  }

  static void addCategories(
    Iterable<Category> categoryList, {
    Database? db,
  }) async {
    db ??= await DatabaseManager.instance.database;
    final Batch batch = db.batch();

    for (final Category category in categoryList) {
      batch.insert(_tableName, category.toJson());
    }

    await batch.commit(noResult: true);
  }

  static void deleteCategoryById(String categoryId, DateTime now) async {
    final Database db = await DatabaseManager.instance.database;
    db.update(
      _tableName,
      {"isDeleted": 1, "updatedAt": now.toIso8601String()},
      where: "id = ?",
      whereArgs: [categoryId],
    );
  }

  static void editCategoryById(
    String categoryId,
    Map<String, dynamic> json,
  ) async {
    final Database db = await DatabaseManager.instance.database;
    db.update(_tableName, json, where: "id = ?", whereArgs: [categoryId]);
  }

  static void updateCategoryPositions(Iterable<Category> categoryList) async {
    final Database db = await DatabaseManager.instance.database;
    final Batch batch = db.batch();

    for (int index = 0; index < categoryList.length; index++) {
      final Category category = categoryList.elementAt(index);
      batch.update(
        _tableName,
        {"position": index},
        where: "id = ?",
        whereArgs: [category.id],
      );
    }

    batch.commit(noResult: true);
  }

  static Future<Iterable<Category>> loadCategories() async {
    final Database db = await DatabaseManager.instance.database;
    return (await db.query(
      _tableName,
      orderBy: "position ASC, id ASC",
    )).map((json) => Category.fromJson(json));
  }
}
