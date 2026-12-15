import 'package:ez_expense/database/database_manager.dart';
import 'package:ez_expense/models/category.dart';
import 'package:sqflite/sqflite.dart';

class CategoryDatabaseHelper {
  static final String _tableName = DatabaseManager.categoryTableName;

  static void addCategory(Category category) async {
    final Database db = await DatabaseManager.instance.database;
    await db.insert(_tableName, category.toJson());
  }
}
