import 'package:excel_plus/excel_plus.dart';
import 'package:ez_expense/storage/category_database_helper.dart';
import 'package:ez_expense/storage/expense_database_helper.dart';
import 'package:ez_expense/storage/expense_template_database_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

enum DatabaseImportResult {
  success,
  fileNotPicked,
  incompatibleVersion,
  corruptedData,
}

class DatabaseManager {
  static const String _databaseName = "ezexepense.db";
  static const int databaseVersion = 1;

  static const String categoryTableName = "categories";
  static const String expenseTableName = "expenses";
  static const String templateTableName = "templates";

  static Future<String> get databasePath async =>
      join(await getDatabasesPath(), _databaseName);

  DatabaseManager._privateConstructor();
  static final DatabaseManager instance = DatabaseManager._privateConstructor();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    return openDatabase(
      await databasePath,
      version: databaseVersion,
      onCreate: _onCreate,
    );
  }

  void _onCreate(Database db, int version) async {
    await db.execute(
      "CREATE TABLE $categoryTableName ("
      "id TEXT PRIMARY KEY,"
      "position INTEGER NOT NULL DEFAULT 0,"
      "name TEXT NOT NULL,"
      "colorIndex INTEGER NOT NULL,"
      "iconIndex INTEGER NOT NULL,"
      "spendingRatio REAL,"
      "isHidden INTEGER NOT NULL"
      ")",
    );

    await db.execute(
      "CREATE TABLE $expenseTableName ("
      "id TEXT PRIMARY KEY,"
      "amount REAL NOT NULL,"
      "categoryId TEXT,"
      "description TEXT,"
      "merchant TEXT,"
      "createdAt TEXT NOT NULL,"
      "updatedAt TEXT NOT NULL"
      ")",
    );

    await db.execute(
      "CREATE TABLE $templateTableName ("
      "id TEXT PRIMARY KEY,"
      "name TEXT NOT NULL,"
      "expenseUpdate BLOB NOT NULL,"
      "timesUsed INTEGER NOT NULL"
      ")",
    );

    CategoryDatabaseHelper.resetCategories(db: db);
  }

  static Future<void> resetDatabase() async {
    await ExpenseDatabaseHelper.resetExpenses();
    await ExpenseTemplateDatabaseHelper.resetTemplates();
    await CategoryDatabaseHelper.resetCategories();
  }

  static void debugDeleteDatabase() async {
    await deleteDatabase(await databasePath);
  }

  static Future<Map<String, dynamic>> exportJson() async {
    return {
      "version": databaseVersion,
      "createdAt": DateTime.now().toIso8601String(),
      "categories": await CategoryDatabaseHelper.exportCategories(),
      "expenses": await ExpenseDatabaseHelper.exportExpenses(),
      "expenseTemplates": await ExpenseTemplateDatabaseHelper.exportTemplates(),
    };
  }

  static Future<DatabaseImportResult> importJson(
    Map<String, dynamic>? json,
  ) async {
    if (json == null) return DatabaseImportResult.fileNotPicked;

    final Batch batch = (await instance.database).batch();

    try {
      final int version = json["version"];

      final List<Future<DatabaseImportResult> Function()> operations = [
        () => CategoryDatabaseHelper.importCategories(
          json,
          version: version,
          batch: batch,
        ),
        () => ExpenseDatabaseHelper.importExpenses(
          json,
          version: version,
          batch: batch,
        ),
        () => ExpenseTemplateDatabaseHelper.importTemplates(
          json,
          version: version,
          batch: batch,
        ),
      ];

      for (final operation in operations) {
        final DatabaseImportResult result = await operation();
        if (result != DatabaseImportResult.success) {
          return result;
        }
      }

      batch.commit();
      return DatabaseImportResult.success;
    } catch (error) {
      if (kDebugMode) debugPrint("Failed to load backup");
    }

    return DatabaseImportResult.corruptedData;
  }

  static Future<List<int>?> exportExcel() async {
    final Excel excel = Excel.createExcel();
    final Sheet sheet = excel["Sheet1"];

    final Iterable<Map<String, dynamic>> expenseRows =
        await ExpenseDatabaseHelper.exportExpensesForExcel();

    if (expenseRows.firstOrNull == null) return [];
    final List<String> headers = expenseRows.first.keys.toList();

    final CellStyle headerStyle = CellStyle(
      bold: true,
      fontColorHex: ExcelColor.white,
      backgroundColorHex: ExcelColor.green400,
      verticalAlign: VerticalAlign.Center,
      horizontalAlign: HorizontalAlign.Center,
    );

    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0),
      TextCellValue("S.No"),
      cellStyle: headerStyle,
    );
    for (int col = 0; col < headers.length; col++) {
      sheet.updateCell(
        CellIndex.indexByColumnRow(columnIndex: col + 1, rowIndex: 0),
        TextCellValue(headers[col]),
        cellStyle: headerStyle,
      );
    }

    final CellStyle defaultCellStyle = CellStyle(
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    for (int i = 0; i < expenseRows.length; i++) {
      final Map<String, dynamic> expenseRow = expenseRows.elementAt(i);

      sheet.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: i + 1),
        IntCellValue(i + 1),
        cellStyle: defaultCellStyle,
      );

      sheet.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: i + 1),
        DoubleCellValue(expenseRow["Amount"]),
        cellStyle: defaultCellStyle,
      );

      sheet.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: i + 1),
        DateCellValue.fromDateTime(DateTime.parse(expenseRow["Date"])),
        cellStyle: defaultCellStyle,
      );

      for (int j = 2; j <= 4; j++) {
        sheet.updateCell(
          CellIndex.indexByColumnRow(columnIndex: j + 1, rowIndex: i + 1),
          TextCellValue(expenseRow[headers[j]] ?? ""),
          cellStyle: defaultCellStyle,
        );
      }
    }

    return excel.encode();
  }
}
