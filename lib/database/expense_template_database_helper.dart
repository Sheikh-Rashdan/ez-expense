import 'package:ez_expense/database/database_manager.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:sqflite/sqflite.dart';

class ExpenseTemplateDatabaseHelper {
  static final String _tableName = DatabaseManager.templateTableName;

  static Future<Iterable<ExpenseTemplate>> loadTemplates() async {
    final Database db = await DatabaseManager.instance.database;
    return (await db.query(
      _tableName,
      orderBy: "timesUsed DESC, updatedAt DESC, id ASC",
    )).map((json) => ExpenseTemplate.fromJson(json));
  }

  static void addTemplate(ExpenseTemplate template) async {
    final Database db = await DatabaseManager.instance.database;
    db.insert(_tableName, template.toJson());
  }

  static void deleteTemplateById(String templateId) async {
    final Database db = await DatabaseManager.instance.database;
    db.delete(_tableName, where: "id = ?", whereArgs: [templateId]);
  }

  static void editTemplateById(
    String templateId,
    Map<String, dynamic> json,
  ) async {
    final Database db = await DatabaseManager.instance.database;
    db.update(_tableName, json, where: "id = ?", whereArgs: [templateId]);
  }
}
