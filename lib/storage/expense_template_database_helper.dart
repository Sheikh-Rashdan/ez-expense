import 'dart:convert';

import 'package:ez_expense/storage/database_manager.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/utilities/database.dart';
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

  static Future<Iterable<Map<String, dynamic>>> exportTemplates() async {
    final Database db = await DatabaseManager.instance.database;
    return await db.query(_tableName);
  }

  static Future<DatabaseImportResult> importTemplates(
    Map<String, dynamic> json, {
    required int version,
    required Batch batch,
  }) async {
    if (version == 1) {
      batch.delete(_tableName);

      final List<dynamic> templateListJson = json["expenseTemplates"];
      for (final Map<String, dynamic> templateJson in templateListJson) {
        batch.insert(_tableName, templateJson);
      }

      return DatabaseImportResult.success;
    }

    return DatabaseImportResult.incompatibleVersion;
  }

  static void addTemplate(ExpenseTemplate template) async {
    final Database db = await DatabaseManager.instance.database;
    db.insert(_tableName, template.toJson());
  }

  static void deleteTemplateById(String templateId) async {
    final Database db = await DatabaseManager.instance.database;
    db.delete(_tableName, where: "id = ?", whereArgs: [templateId]);
  }

  static Future<void> resetTemplates() async {
    final Database db = await DatabaseManager.instance.database;

    db.delete(_tableName);
  }

  static void editTemplateById(
    String templateId,
    Map<String, dynamic> json,
  ) async {
    final Database db = await DatabaseManager.instance.database;
    db.update(_tableName, json, where: "id = ?", whereArgs: [templateId]);
  }

  static void removeCategoryFromTemplatesById(
    List<String> templateIds,
    String categoryId,
    DateTime now,
  ) async {
    final Database db = await DatabaseManager.instance.database;

    final String placeholders = getPlaceholders(templateIds.length);

    final List<Map<String, dynamic>> resultingTemplates = await db.query(
      _tableName,
      where: ("id in ($placeholders)"),
      whereArgs: templateIds,
    );

    final Batch batch = db.batch();

    final String dateTimeString = now.toIso8601String();

    for (final resultingTemplate in resultingTemplates) {
      final Map<String, dynamic> expenseUpdateMap = jsonDecode(
        resultingTemplate["expenseUpdate"] as String,
      );
      final String templateId = resultingTemplate["id"] as String;

      expenseUpdateMap["categoryId"] = null;
      batch.update(
        _tableName,
        {
          "expenseUpdate": jsonEncode(expenseUpdateMap),
          "updatedAt": dateTimeString,
        },
        where: "id = ?",
        whereArgs: [templateId],
      );
    }

    batch.commit();
  }
}
