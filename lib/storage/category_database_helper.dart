import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/storage/database_manager.dart';
import 'package:ez_expense/storage/expense_database_helper.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/utilities/database.dart';
import 'package:sqflite/sqflite.dart';

class CategoryDatabaseHelper {
  static final String _tableName = DatabaseManager.categoryTableName;

  static Future<Iterable<Category>> loadCategories() async {
    final Database db = await DatabaseManager.instance.database;

    permanentlyRemoveUnusedDeletedCategories();

    return (await db.query(
      _tableName,
      orderBy: "isDeleted ASC, position ASC, id ASC",
    )).map((json) => Category.fromJson(json));
  }

  static Future<Iterable<Map<String, dynamic>>> exportCategories() async {
    final Database db = await DatabaseManager.instance.database;
    return await db.query(_tableName);
  }

  static Future<DatabaseImportResult> importCategories(
    Map<String, dynamic> json, {
    required int version,
    required Batch batch,
  }) async {
    if (version == 1) {
      batch.delete(_tableName);

      final List<dynamic> categoryListJson = json["categories"];
      for (final Map<String, dynamic> categoryJson in categoryListJson) {
        batch.insert(_tableName, categoryJson);
      }

      return DatabaseImportResult.success;
    }

    return DatabaseImportResult.incompatibleVersion;
  }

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

  static void permanentlyRemoveUnusedDeletedCategories() async {
    final Database db = await DatabaseManager.instance.database;

    final List<String> usedCategoryIds =
        (await ExpenseDatabaseHelper.getUsedCategoryIds()).toList();
    final String placeholders = getPlaceholders(usedCategoryIds.length);

    db.delete(
      _tableName,
      where: "isDeleted = 1 AND id not in ($placeholders)",
      whereArgs: usedCategoryIds,
    );
  }

  static Future<void> resetCategories({Database? db}) async {
    db ??= await DatabaseManager.instance.database;

    db.delete(_tableName);
    CategoryDatabaseHelper.addCategories(KCategory.defaultCategories, db: db);
  }

  static void editCategoryById(
    String categoryId,
    Map<String, dynamic> json,
  ) async {
    if (json.isEmpty) return;
    final Database db = await DatabaseManager.instance.database;
    db.update(_tableName, json, where: "id = ?", whereArgs: [categoryId]);
  }
}
