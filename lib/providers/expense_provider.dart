import 'package:ez_expense/providers/settings_provider.dart';
import 'package:ez_expense/storage/expense_database_helper.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_filter_provider.dart';
import 'package:ez_expense/utilities/expense_month_year.dart';
import 'package:ez_expense/utilities/field_update.dart';
import 'package:ez_expense/utilities/search.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class ExpenseProvider with ChangeNotifier {
  final CategoryProvider categoryProvider;

  final List<Expense> _expenseList = [];
  final Set<String> _merchantNames = {};

  List<Expense> get expenseList => _expenseList;
  bool get expensesExist => _expenseList.isNotEmpty;

  Set<String> get merchantNames => _merchantNames;

  ExpenseProvider(this.categoryProvider) {
    _loadExpenses();
    _loadMerchantNames();
  }

  void _loadExpenses() async {
    _expenseList.addAll(await ExpenseDatabaseHelper.loadExpenses());
    notifyListeners();
  }

  void _loadMerchantNames() async {
    _merchantNames.addAll(await ExpenseDatabaseHelper.loadMerchantNames());
    notifyListeners();
  }

  List<Expense> getFilteredExpenses(
    ExpenseFilterProvider expenseFilterProvider, {
    Iterable<Expense>? expenseList,
  }) {
    List<Expense> resultingExpenseList = [...(expenseList ?? _expenseList)];

    final DateTime? filterDateStart = expenseFilterProvider.filterDateStart;
    final DateTime? filterDateEnd = expenseFilterProvider.filterDateEnd;
    final double? filterAmountStart =
        expenseFilterProvider.filterAmountStartValue;
    final double? filterAmountEnd = expenseFilterProvider.filterAmountEndValue;
    final Set<String?> filterCategoryIdList =
        expenseFilterProvider.filterCategoryIdList;
    final String filterSearchText = expenseFilterProvider.filterSearchText;

    final Map<String?, String> categoryIdNameMap = {};

    if (expenseFilterProvider.isFiltering) {
      if (filterDateStart != null || filterDateEnd != null) {
        resultingExpenseList = getExpenseWithinDateRange(
          filterDateStart ?? DateTime(0),
          filterDateEnd ?? normalizeDateTime(DateTime.now()),
        );
      }
      if (filterAmountStart != null || filterAmountEnd != null) {
        resultingExpenseList.retainWhere(
          (expense) =>
              expense.amount >= (filterAmountStart ?? 0) &&
              expense.amount <= (filterAmountEnd ?? double.infinity),
        );
      }
      if (filterCategoryIdList.isNotEmpty) {
        resultingExpenseList.retainWhere(
          (expense) => filterCategoryIdList.contains(expense.categoryId),
        );
      }
      if (filterSearchText.isNotEmpty) {
        resultingExpenseList = fuzzyWuzzySearch(
          query: filterSearchText,
          choices: resultingExpenseList,
          cutoff: 40,
          sorted: false,
          getter: (expense) {
            final String categoryName = categoryIdNameMap.putIfAbsent(
              expense.categoryId,
              () => getExpenseCategory(expense)?.name ?? "",
            );
            return "$categoryName ${expense.merchant} ${expense.description}";
          },
        ).toList();
      }
    }

    return resultingExpenseList;
  }

  Map<String, List<Expense>> getFilteredMonthwiseExpenses(
    ExpenseFilterProvider expenseFilterProvider,
  ) {
    final Map<String, List<Expense>> expenseGroups = {};
    final List<Expense> filteredExpenseList = getFilteredExpenses(
      expenseFilterProvider,
    );

    for (Expense expense in filteredExpenseList) {
      final String key = getExpenseGroupKey(expense);
      if (expenseGroups.containsKey(key)) {
        expenseGroups[key]?.add(expense);
      } else {
        expenseGroups[key] = [expense];
      }
    }
    return expenseGroups;
  }

  List<Expense> getExpenseWithinDateRange(
    DateTime startDate,
    DateTime endDate,
  ) {
    if (startDate.isAfter(endDate)) {
      (startDate, endDate) = (endDate, startDate);
    }

    final int startIndex = _expenseListFirstIndexWhere(
      (date) => !date.isAfter(endDate),
    );
    final int endIndex = _expenseListFirstIndexWhere(
      (date) => date.isBefore(startDate),
    );

    return _expenseList.sublist(startIndex, endIndex);
  }

  int _expenseListFirstIndexWhere(bool Function(DateTime createdAt) reached) {
    int lower = 0, higher = _expenseList.length;

    while (lower < higher) {
      final int middle = (lower + higher) ~/ 2;

      if (reached(_expenseList[middle].createdAt)) {
        higher = middle;
      } else {
        lower = middle + 1;
      }
    }

    return lower;
  }

  Iterable<String> getFilteredMerchantNames(String searchText) {
    return fuzzyWuzzySearch<String>(
      query: searchText,
      choices: _merchantNames.toList(),
      limit: 10,
    );
  }

  Expense? getExpenseById(String id) {
    return _expenseList.cast<Expense?>().firstWhere(
      (expense) => expense?.id == id,
      orElse: () => null,
    );
  }

  List<Expense> getExpenseListByIds(Set<String> idList) {
    return _expenseList
        .where((expense) => idList.contains(expense.id))
        .toList();
  }

  Category? getExpenseCategory(Expense expense) {
    if (expense.categoryId == null) return null;
    return categoryProvider.getCategoryById(expense.categoryId!);
  }

  ExpenseUpdate findCommonValues(Set<String> idList) {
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
      (expense) => normalizeDateTime(expense.createdAt),
    );

    return ExpenseUpdate(
      amount: amountField,
      categoryId: categoryIdField,
      description: descriptionField,
      merchant: merchantField,
      createdAt: createdAtField,
    );
  }

  String addExpense({
    required double amount,
    String? categoryId,
    String? description,
    String? merchant,
    required DateTime createdAt,
  }) {
    final Expense newExpense = Expense(
      amount: amount,
      categoryId: categoryId,
      description: description,
      merchant: merchant,
      createdAt: createdAt,
    );

    if (createdAt == normalizeDateTime(DateTime.now())) {
      _expenseList.insert(0, newExpense);
    } else {
      final int resultingIndex = _expenseListFirstIndexWhere(
        (date) => !date.isAfter(createdAt),
      );
      _expenseList.insert(resultingIndex, newExpense);
    }

    ExpenseDatabaseHelper.addExpense(newExpense);

    notifyListeners();
    return newExpense.id;
  }

  void deleteExpensesById(Set<String> expenseIdList) {
    _expenseList.removeWhere((expense) => expenseIdList.contains(expense.id));

    ExpenseDatabaseHelper.deleteExpensesById(expenseIdList.toList());

    notifyListeners();
  }

  void _editExpense(Expense expense, ExpenseUpdate update, DateTime now) {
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

    expense.updatedAt = now;
  }

  void editExpenseListByIds(Set<String> idList, ExpenseUpdate update) {
    List<Expense> resultingExpenseList = getExpenseListByIds(idList);

    DateTime now = DateTime.now();

    for (Expense expense in resultingExpenseList) {
      _editExpense(expense, update, now);
    }

    if (update.createdAt.isSet) {
      _expenseList.removeWhere((expense) => idList.contains(expense.id));

      final DateTime newDate = update.createdAt.value!;
      final int insertIndex = _expenseListFirstIndexWhere(
        (date) => !date.isAfter(newDate),
      );

      resultingExpenseList.sort((a, b) => a.id.compareTo(b.id));
      _expenseList.insertAll(insertIndex, resultingExpenseList);
    }

    ExpenseDatabaseHelper.editExpensesById(idList.toList(), {
      "updatedAt": now.toIso8601String(),
      ...update.toJson(),
    });

    notifyListeners();
  }

  double getExpenseListSum(Iterable<Expense> expenseList) {
    return expenseList.fold(
      0,
      (previousValue, expense) => previousValue + expense.amount,
    );
  }

  double getExpenseGroupSum(Map<String, List<Expense>> expenseGroupMap) {
    return getExpenseListSum(
      expenseGroupMap.values.expand((expenses) => expenses),
    );
  }

  List<double> getWeekExpenseAmounts() {
    final List<Expense> weekExpenses = getExpenseWithinDateRange(
      normalizeDateTime(DateTime.now()).subtract(Duration(days: 7)),
      normalizeDateTime(DateTime.now()),
    );
    final List<double> weekExpenseAmounts = List<double>.generate(
      7,
      (index) => 0,
    );
    final DateTime today = normalizeDateTime(DateTime.now());

    for (int daysBefore = 0; daysBefore < 7; daysBefore++) {
      for (Expense expense in weekExpenses) {
        if (expense.createdAt.isAtSameMomentAs(
          today.subtract(Duration(days: daysBefore)),
        )) {
          weekExpenseAmounts[7 - daysBefore - 1] += expense.amount;
        }
      }
    }

    return weekExpenseAmounts;
  }

  double getMonthTotalExpense() {
    final DateTime now = DateTime.now();
    final DateTime thisMonth = DateTime(now.year, now.month);
    final DateTime nextMonth = DateTime(now.year, now.month + 1, 0);

    return getExpenseListSum(getExpenseWithinDateRange(thisMonth, nextMonth));
  }

  double getMonthTotalExpenseForCategory(String categoryId) {
    final DateTime now = DateTime.now();
    final DateTime thisMonth = DateTime(now.year, now.month);
    final DateTime nextMonth = DateTime(now.year, now.month + 1, 0);

    final List<Expense> monthExpenseList = getExpenseWithinDateRange(
      thisMonth,
      nextMonth,
    );

    return getExpenseListSum(
      monthExpenseList
        ..retainWhere((expense) => expense.categoryId == categoryId),
    );
  }

  double getWeeklyAverageSpentThisMonth() {
    final int days = DateTime.now().day;
    final double monthTotal = getMonthTotalExpense();
    return monthTotal / days * 7;
  }

  double getWeeklyAverageCanSpendThisMonth(int monthlyGoal) {
    final DateTime now = DateTime.now();
    final int days = DateTime(now.year, now.month + 1, 0).day - now.day + 1;
    final double monthTotalCanSpend = monthlyGoal - getMonthTotalExpense();
    return monthTotalCanSpend / days * 7;
  }

  double getWeeklyAverageShouldSpendThisMonth(int monthlyGoal) {
    final DateTime now = DateTime.now();
    final int days = DateTime(now.year, now.month + 1, 0).day;
    return monthlyGoal / days * 7;
  }

  bool isOnTrack(SettingsProvider settingsProvider) {
    final bool monthlyGoalSet = settingsProvider.monthlyGoalSet;
    final int? monthlyGoal = settingsProvider.monthlyGoal;

    return !monthlyGoalSet ||
        getWeeklyAverageSpentThisMonth().floor() <=
            getWeeklyAverageShouldSpendThisMonth(monthlyGoal!).floor();
  }

  bool isOverSpending(SettingsProvider settingsProvider) {
    final bool monthlyGoalSet = settingsProvider.monthlyGoalSet;
    final int? monthlyGoal = settingsProvider.monthlyGoal;

    final int monthTotalExpenseInt = getMonthTotalExpense().floor();
    final double monthExpenseLimitPercentage = monthlyGoalSet
        ? (monthTotalExpenseInt / monthlyGoal!)
        : 0;
    return monthExpenseLimitPercentage >= 1;
  }
}
