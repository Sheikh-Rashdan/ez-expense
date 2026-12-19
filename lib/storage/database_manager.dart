import 'package:ez_expense/storage/category_database_helper.dart';
import 'package:ez_expense/storage/expense_database_helper.dart';
import 'package:ez_expense/storage/expense_template_database_helper.dart';
import 'package:ez_expense/storage/file_manager.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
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
  static const int _databaseVersion = 1;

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
      version: _databaseVersion,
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
      "isDeleted INTEGER NOT NULL,"
      "createdAt TEXT NOT NULL,"
      "updatedAt TEXT NOT NULL"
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
      "timesUsed INTEGER NOT NULL,"
      "updatedAt TEXT NOT NULL"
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

  static Future<Uri?> exportJson() async {
    final Map<String, dynamic> json = {
      "version": _databaseVersion,
      "categories": await CategoryDatabaseHelper.exportCategories(),
      "expenses": await ExpenseDatabaseHelper.exportExpenses(),
      "expenseTemplates": await ExpenseTemplateDatabaseHelper.exportTemplates(),
    };

    return await FileManager.saveJsonFile(
      title: "Save Backup",
      name:
          "EzExpense_Backup_${DateFormat("yy-MM-dd_HH-mm-ss").format(DateTime.now())}.json",
      json: json,
    );
  }

  static Future<DatabaseImportResult> importJson() async {
    final Map<String, dynamic>? json = await FileManager.loadJsonFile(
      title: "Load Backup",
    );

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
    } catch (error, stackTrace) {
      Logger().e("Failed to load backup", error: error, stackTrace: stackTrace);
    }

    return DatabaseImportResult.corruptedData;
  }
}
