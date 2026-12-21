import 'package:ez_expense/constants/k_storage_keys.dart';
import 'package:ez_expense/storage/expense_template_database_helper.dart';
import 'package:ez_expense/storage/shared_prefs_manager.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/utilities/field_update.dart';
import 'package:ez_expense/utilities/search.dart';
import 'package:material_ui/material_ui.dart';

class ExpenseTemplateProvider with ChangeNotifier {
  final List<ExpenseTemplate> _expenseTemplateList = [];
  ExpenseUpdate? _lastExpense;

  final TextEditingController _searchController = TextEditingController();

  ExpenseTemplateProvider() {
    _loadTemplates();
    _loadLastExpense();

    _searchController.addListener(notifyListeners);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExpenseTemplate> get expenseTemplateList => _expenseTemplateList;
  bool get expenseTemplatesExist => _expenseTemplateList.isNotEmpty;

  ExpenseUpdate? get lastExpense => _lastExpense;
  bool get lastExpenseAvailable => _lastExpense != null;

  TextEditingController get searchController => _searchController;
  Iterable<ExpenseTemplate> get filteredExpenseTemplateList =>
      _searchController.text.isNotEmpty
      ? fuzzyWuzzySearch(
          query: _searchController.text,
          choices: _expenseTemplateList,
          getter: (expenseTemplate) => expenseTemplate.name,
        )
      : _expenseTemplateList;

  void _loadTemplates() async {
    _expenseTemplateList.addAll(
      await ExpenseTemplateDatabaseHelper.loadTemplates(),
    );
    notifyListeners();
  }

  void _loadLastExpense() async {
    final Map<String, dynamic> lastExpenseJson =
        await SharedPrefsManager.getJson(
          KStorageKeys.lastExpenseKey,
          defaultValue: {},
        );
    _lastExpense = lastExpenseJson.isNotEmpty
        ? ExpenseUpdate.fromJson(lastExpenseJson)
        : null;

    notifyListeners();
  }

  ExpenseTemplate? getExpenseTemplateById(String id) {
    return _expenseTemplateList.cast<ExpenseTemplate?>().firstWhere(
      (expenseTemplate) => expenseTemplate?.id == id,
      orElse: () => null,
    );
  }

  String addExpenseTemplate({
    required String name,
    required ExpenseUpdate expenseUpdate,
  }) {
    final ExpenseTemplate newExpenseTemplate = ExpenseTemplate(
      name: name,
      expenseUpdate: expenseUpdate,
    );

    _expenseTemplateList.add(newExpenseTemplate);

    ExpenseTemplateDatabaseHelper.addTemplate(newExpenseTemplate);

    notifyListeners();
    return newExpenseTemplate.id;
  }

  void deleteExpenseTemplateById(String expenseTemplateId) {
    _expenseTemplateList.removeWhere(
      (expenseTemplate) => expenseTemplate.id == expenseTemplateId,
    );

    ExpenseTemplateDatabaseHelper.deleteTemplateById(expenseTemplateId);

    notifyListeners();
  }

  void editExpenseTemplateById({
    required String id,
    String? name,
    required ExpenseUpdate expenseUpdate,
  }) {
    ExpenseTemplate? expenseTemplate = getExpenseTemplateById(id);

    if (expenseTemplate?.id == null) return;

    expenseTemplate!.name = name ?? expenseTemplate.name;
    expenseTemplate.expenseUpdate = expenseUpdate;
    expenseTemplate.updatedAt = DateTime.now();

    ExpenseTemplateDatabaseHelper.editTemplateById(
      id,
      expenseTemplate.toUpdateJson(),
    );

    notifyListeners();
  }

  void removeCategoryFromExpenseTemplates({required String categoryId}) {
    Set<ExpenseTemplate> resultingExpenseTemplateList = _expenseTemplateList
        .where(
          (expenseTemplate) =>
              expenseTemplate.expenseUpdate.categoryId.value == categoryId,
        )
        .toSet();

    final DateTime now = DateTime.now();

    for (final ExpenseTemplate expenseTemplate
        in resultingExpenseTemplateList) {
      expenseTemplate.expenseUpdate = expenseTemplate.expenseUpdate.copyWith(
        categoryId: FieldUpdate.unset(),
      );
      expenseTemplate.updatedAt = now;
    }

    final List<String> idList = resultingExpenseTemplateList
        .map((expenseTemplate) => expenseTemplate.id)
        .toList();
    ExpenseTemplateDatabaseHelper.removeCategoryFromTemplatesById(
      idList,
      categoryId,
      now,
    );

    notifyListeners();
  }

  void saveLastExpense(ExpenseUpdate lastExpenseUpdate) {
    _lastExpense = lastExpenseUpdate;

    SharedPrefsManager.setJson(
      KStorageKeys.lastExpenseKey,
      _lastExpense!.toJson(),
    );

    notifyListeners();
  }

  void onUseTemplate(ExpenseTemplate expenseTemplate) {
    final DateTime now = DateTime.now();

    expenseTemplate.timesUsed++;
    expenseTemplate.updatedAt = now;
    ExpenseTemplateDatabaseHelper.editTemplateById(expenseTemplate.id, {
      "timesUsed": expenseTemplate.timesUsed,
      "updatedAt": now.toIso8601String(),
    });
    _reorderTemplates(expenseTemplate);
  }

  void _reorderTemplates(ExpenseTemplate changedExpenseTemplate) {
    _expenseTemplateList.sort((a, b) => b.timesUsed.compareTo(a.timesUsed));
  }

  bool getExpenseTemplatesDependentOnCategory(String categoryId) {
    return _expenseTemplateList.any(
      (expenseTemplate) =>
          expenseTemplate.expenseUpdate.categoryId.value == categoryId,
    );
  }
}
