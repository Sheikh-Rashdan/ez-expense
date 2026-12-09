import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/utilities/expense_month_year.dart';
import 'package:ez_expense/utilities/field_update.dart';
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
    _expenseList.insert(0, newExpense);
    notifyListeners();
    return newExpense.id;
  }

  void editExpense(
    Expense expense,
    ExpenseUpdate update, {
    bool doNotifyListeners = true,
  }) {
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
    List<Expense> resultingExpenseList = getExpenseListByIds(idList);

    for (Expense expense in resultingExpenseList) {
      editExpense(expense, update, doNotifyListeners: false);
    }

    if (update.createdAt.isSet) {
      deleteExpensesById(idList);
      DateTime newDate = update.createdAt.value!;

      int lower = 0, higher = _expenseList.length - 1, middle = 0;
      while (lower <= higher) {
        middle = ((lower + higher) / 2).floor();
        DateTime middleElementcreatedAt = _expenseList[middle].createdAt;
        DateTime normalizedMiddleElementcreatedAt = DateTime(
          middleElementcreatedAt.year,
          middleElementcreatedAt.month,
          middleElementcreatedAt.day,
        );
        int dateComparison = newDate.compareTo(
          normalizedMiddleElementcreatedAt,
        );
        if (dateComparison == 0) {
          break;
        } else if (dateComparison > 0) {
          higher = middle - 1;
        } else {
          lower = middle + 1;
        }
      }
      _expenseList.insertAll(lower, resultingExpenseList);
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

  ExpenseUpdate findCommonValues(List<String> idList) {
    FieldUpdate<T> getCommonValue<T>(
      List<Expense> expenses,
      T? Function(Expense expense) selector,
    ) {
      if (expenses.isEmpty) return FieldUpdate.unset();

      final firstValue = selector(expenses.first);

      for (Expense expense in expenses.skip(1)) {
        if (selector(expense) != firstValue) {
          return FieldUpdate.set(null);
        }
      }

      return FieldUpdate.set(firstValue);
    }

    final List<Expense> resultingExpenseList = getExpenseListByIds(idList);

    final FieldUpdate<double> amountField = getCommonValue<double>(
      resultingExpenseList,
      (expense) => expense.amount,
    );
    final FieldUpdate<String> categoryIdField = getCommonValue<String>(
      resultingExpenseList,
      (expense) => expense.categoryId,
    );
    final FieldUpdate<String> descriptionField = getCommonValue<String>(
      resultingExpenseList,
      (expense) => expense.description,
    );
    final FieldUpdate<String> merchantField = getCommonValue<String>(
      resultingExpenseList,
      (expense) => expense.merchant,
    );
    final FieldUpdate<DateTime> createdAtField = getCommonValue<DateTime>(
      resultingExpenseList,
      (expense) => DateTime(
        expense.createdAt.year,
        expense.createdAt.month,
        expense.createdAt.day,
      ),
    );

    return ExpenseUpdate(
      amount: amountField,
      categoryId: categoryIdField,
      description: descriptionField,
      merchant: merchantField,
      createdAt: createdAtField,
    );
  }
}
