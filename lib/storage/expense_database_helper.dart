import 'package:ez_expense/storage/database_manager.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/utilities/database.dart';
import 'package:sqflite/sqflite.dart';

class ExpenseDatabaseHelper {
  static final String _tableName = DatabaseManager.expenseTableName;

  static Future<Iterable<Expense>> loadExpenses() async {
    final Database db = await DatabaseManager.instance.database;
    return (await db.query(
      _tableName,
      orderBy: "createdAt DESC, updatedAt DESC, id ASC",
    )).map((json) => Expense.fromJson(json));
  }

  static Future<Iterable<Map<String, dynamic>>> exportExpenses() async {
    final Database db = await DatabaseManager.instance.database;
    return await db.query(_tableName);
  }

  static Future<Iterable<Map<String, dynamic>>> exportExpensesForExcel() async {
    final Database db = await DatabaseManager.instance.database;
    return await db.rawQuery(
      "SELECT A.amount 'Amount', A.createdAt 'Date', B.name 'Category', A.merchant 'Merchant', A.description 'Description'"
      "FROM $_tableName A "
      "LEFT JOIN ${DatabaseManager.categoryTableName} B "
      "ON A.categoryId = B.id",
    );
  }

  static Future<DatabaseImportResult> importExpenses(
    Map<String, dynamic> json, {
    required int version,
    required Batch batch,
  }) async {
    if (version == 1) {
      batch.delete(_tableName);

      final List<dynamic> expenseListJson = json["expenses"];
      for (final Map<String, dynamic> expenseJson in expenseListJson) {
        batch.insert(_tableName, expenseJson);
      }

      return DatabaseImportResult.success;
    }

    return DatabaseImportResult.incompatibleVersion;
  }

  static Future<Iterable<String>> loadMerchantNames() async {
    final Database db = await DatabaseManager.instance.database;
    return (await db.query(
      _tableName,
      where: "merchant IS NOT NULL",
      columns: ["merchant"],
      distinct: true,
    )).map((json) => json["merchant"] as String);
  }

  static void addExpense(Expense expense) async {
    final Database db = await DatabaseManager.instance.database;
    await db.insert(_tableName, expense.toJson());
  }

  static void deleteExpensesById(List<String> expenseIds) async {
    final Database db = await DatabaseManager.instance.database;

    final String placeholders = getPlaceholders(expenseIds.length);

    await db.delete(
      _tableName,
      where: "id in ($placeholders)",
      whereArgs: expenseIds,
    );
  }

  static Future<void> resetExpenses() async {
    final Database db = await DatabaseManager.instance.database;

    await db.delete(_tableName);
  }

  static void editExpensesById(
    List<String> expenseIds,
    Map<String, dynamic> json,
  ) async {
    if (json.isEmpty) return;

    final Database db = await DatabaseManager.instance.database;

    final String placeholders = getPlaceholders(expenseIds.length);

    await db.update(
      _tableName,
      json,
      where: "id in ($placeholders)",
      whereArgs: expenseIds,
    );
  }

  static Future<Iterable<String>> getUsedCategoryIds() async {
    final Database db = await DatabaseManager.instance.database;
    return (await db.query(
      _tableName,
      columns: ["categoryId"],
      where: "categoryId IS NOT NULL",
      distinct: true,
    )).map((json) => json["categoryId"] as String);
  }
}
