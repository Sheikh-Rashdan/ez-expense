import 'package:ez_expense/models/expense.dart';
import 'package:flutter/material.dart';

class ExpenseTemplateProvider with ChangeNotifier {
  final List<ExpenseTemplate> _expenseTemplateList = [];
  ExpenseUpdate? _lastExpense;

  List<ExpenseTemplate> get expenseTemplateList => _expenseTemplateList;
  bool get expenseTemplatesExist => _expenseTemplateList.isNotEmpty;

  ExpenseUpdate? get lastExpense => _lastExpense;
  bool get lastExpenseAvailable => _lastExpense != null;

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
    final ExpenseTemplate expenseTemplate = ExpenseTemplate(
      name: name,
      expenseUpdate: expenseUpdate,
    );
    _expenseTemplateList.insert(0, expenseTemplate);
    notifyListeners();
    return expenseTemplate.id;
  }

  void onUseTemplate(ExpenseTemplate expenseTemplate) {
    expenseTemplate.timesUsed++;
    _reorderTemplates(expenseTemplate);
  }

  void editExpenseTemplateById({
    required String id,
    String? name,
    ExpenseUpdate? expenseUpdate,
  }) {
    ExpenseTemplate? expenseTemplate = getExpenseTemplateById(id);

    if (expenseTemplate?.id != null) return;

    expenseTemplate!.name = name ?? expenseTemplate.name;
    expenseTemplate.expenseUpdate =
        expenseUpdate ?? expenseTemplate.expenseUpdate;
    expenseTemplate.updatedAt = DateTime.now();

    notifyListeners();
  }

  void deleteExpenseTemplateById(String expenseTemplateId) {
    _expenseTemplateList.removeWhere(
      (expenseTemplate) => expenseTemplate.id == expenseTemplateId,
    );
  }

  void saveLastExpense(ExpenseUpdate lastExpenseUpdate) {
    _lastExpense = lastExpenseUpdate;
    notifyListeners();
  }

  void _reorderTemplates(ExpenseTemplate changedExpenseTemplate) {
    _expenseTemplateList.sort((a, b) => b.timesUsed.compareTo(a.timesUsed));
  }
}
