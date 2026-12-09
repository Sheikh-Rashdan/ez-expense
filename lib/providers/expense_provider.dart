import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/utilities/expense_month_year.dart';
import 'package:flutter/cupertino.dart';

class ExpenseProvider with ChangeNotifier {
  final List<Expense> _expenseList = [];

  List<Expense> get expenseList => _expenseList;

  ExpenseProvider() {
    _loadExpenses();
  }

  void _loadExpenses() {
    notifyListeners();
  }

  // TODO: implement filtering
  Map<String, List<Expense>> getFilteredMonthwiseExpenses() {
    final Map<String, List<Expense>> expenseGroups = {};
    for (Expense expense in _expenseList) {
      final String key = getExpenseGroupKey(expense);
      if (expenseGroups.containsKey(key)) {
        expenseGroups[key]?.add(expense);
      } else {
        expenseGroups[key] = [expense];
      }
    }
    return expenseGroups;
  }

  String addExpense({
    String? id,
    required double amount,
    String? categoryId,
    String? description,
    String? merchant,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final Expense newExpense = Expense(
      id: id,
      amount: amount,
      categoryId: categoryId,
      description: description,
      merchant: merchant,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
    _expenseList.add(newExpense);
    notifyListeners();
    return newExpense.id;
  }

  void editExpenseById(
    String id,
    ExpenseUpdate update, {
    bool doNotifyListeners = true,
  }) {
    Expense? expense = getExpenseById(id);
    if (expense == null) return;

    if (update.amount.isSet) {
      expense.amount = update.amount.value!;
    }
    if (update.categoryId.isSet) {
      expense.categoryId = update.categoryId.value;
    }
    if (update.description.isSet) {
      expense.description = update.description.value;
    }
    if (update.merchant.isSet) {
      expense.merchant = update.merchant.value;
    }
    if (update.createdAt.isSet) {
      expense.createdAt = update.createdAt.value!;
    }

    expense.updatedAt = DateTime.now();

    if (doNotifyListeners) {
      notifyListeners();
    }
  }

  void editExpenseListByIds(List<String> idList, ExpenseUpdate update) {
    for (String id in idList) {
      editExpenseById(id, update, doNotifyListeners: false);
    }
    notifyListeners();
  }

  Expense? getExpenseById(String id) {
    for (Expense expense in _expenseList) {
      if (expense.id == id) return expense;
    }
    return null;
  }

  List<Expense> getExpenseListByIds(List<String> idList) {
    final List<Expense> resultingExpenseList = [];
    int totalRetrieved = 0;

    for (Expense expense in _expenseList) {
      if (idList.contains(expense.id)) {
        resultingExpenseList.add(expense);
        if (++totalRetrieved == idList.length) break;
      }
    }

    return resultingExpenseList;
  }

  Category? getExpenseCategoryId(
    Expense expense,
    CategoryProvider categoryProvider,
  ) {
    if (expense.categoryId == null) return null;
    return categoryProvider.getCategoryById(expense.categoryId!);
  }

  double getExpenseListSum(Iterable<Expense> expenseList) {
    return expenseList.fold(
      0,
      (previousValue, expense) => previousValue + expense.amount,
    );
  }

  double getExpenseGroupSum(Map<String, List<Expense>> expenseGroupMap) {
    return expenseGroupMap.values.fold(
      0,
      (previousValue, expenseList) =>
          previousValue + getExpenseListSum(expenseList),
    );
  }

  void deleteExpensesById(List<String> expenseIds) {
    _expenseList.removeWhere((expense) => expenseIds.contains(expense.id));
    notifyListeners();
  }
}
