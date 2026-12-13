import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:flutter/material.dart';

class ExpenseFilterProvider with ChangeNotifier {
  final ExpenseProvider expenseProvider;

  ExpenseFilterProvider(this.expenseProvider) {
    _filterSearchController.addListener(notifyListeners);
  }

  // SELECTING
  final Set<String> _selectedExpenseIdList = {};

  Set<String> get selectedExpenseIdList {
    return _selectedExpenseIdList
        .map<Expense?>((expenseId) => expenseProvider.getExpenseById(expenseId))
        .where(
          (expense) =>
              expense != null &&
              expense.amount >= (filterAmountStartValue ?? 0) &&
              expense.amount <= (filterAmountEndValue ?? double.infinity) &&
              !expense.createdAt.isBefore(filterDateStart ?? DateTime(0)) &&
              !expense.createdAt.isAfter(
                (filterDateEnd ?? normalizeDateTime(DateTime.now())),
              ) &&
              (filterCategoryIdList.contains(expense.categoryId) ||
                  filterCategoryIdList.isEmpty),
        )
        .map((expense) => expense!.id)
        .toSet();
  }

  void toggleSelectExpense(String expenseId) {
    if (_selectedExpenseIdList.contains(expenseId)) {
      _selectedExpenseIdList.remove(expenseId);
    } else {
      _selectedExpenseIdList.add(expenseId);
    }
    notifyListeners();
  }

  void selectAllExpenses() {
    Iterable<String> expenseIdList = expenseProvider
        .getFilteredExpenses(this)
        .map((expense) => expense.id);

    _selectedExpenseIdList.clear();
    _selectedExpenseIdList.addAll(expenseIdList);
    notifyListeners();
  }

  void clearSelectedExpenses() {
    _selectedExpenseIdList.clear();
    notifyListeners();
  }

  bool isExpenseIdSelected(String expenseId) {
    return _selectedExpenseIdList.contains(expenseId);
  }

  // FILTERING
  bool get isFiltering {
    return filterSearchText.isNotEmpty ||
        [
          filterDateStart,
          filterDateEnd,
          filterAmountStartValue,
          filterAmountEndValue,
          filterCategoryIdList.firstOrNull,
        ].any((value) => value != null);
  }

  void clearAllFilters() {
    filterDateStart = null;
    filterDateEnd = null;
    filterAmountStartController.text = "";
    filterAmountEndController.text = "";
    _filterCategoryIdList.clear();
    _filterSearchController.clear();

    notifyListeners();
  }

  // date filtering
  DateTime? _filterDateStart;
  DateTime? _filterDateEnd;

  DateTime? get filterDateStart => _filterDateStart;
  DateTime? get filterDateEnd => _filterDateEnd;

  set filterDateStart(DateTime? dateTime) {
    final DateTime? normalizedDateTime = normalizeDateTimeNullable(dateTime);
    _filterDateStart = normalizedDateTime;
    _verifyDateFilters();
    notifyListeners();
  }

  set filterDateEnd(DateTime? dateTime) {
    final DateTime? normalizedDateTime = normalizeDateTimeNullable(dateTime);
    _filterDateEnd = normalizedDateTime;
    _verifyDateFilters();
    notifyListeners();
  }

  void _verifyDateFilters() {
    if (_filterDateStart == null || _filterDateEnd == null) return;
    if (_filterDateStart!.isBefore(_filterDateEnd!)) return;

    final filterDateStartCopy = _filterDateStart?.copyWith();
    _filterDateStart = _filterDateEnd?.copyWith();
    _filterDateEnd = filterDateStartCopy;
  }

  // amount filtering
  final TextEditingController _filterAmountStartController =
      TextEditingController();
  final TextEditingController _filterAmountEndController =
      TextEditingController();
  bool _invalidAmountValues = false;

  TextEditingController get filterAmountStartController =>
      _filterAmountStartController;
  TextEditingController get filterAmountEndController =>
      _filterAmountEndController;
  double? get filterAmountStartValue =>
      double.tryParse(filterAmountStartController.text.trim());
  double? get filterAmountEndValue =>
      double.tryParse(filterAmountEndController.text.trim());
  bool get invalidAmountValues => _invalidAmountValues;

  void onAmountRangeUpdate() {
    if (filterAmountStartValue != null &&
        filterAmountEndValue != null &&
        filterAmountStartValue! > filterAmountEndValue!) {
      _invalidAmountValues = true;
    } else {
      _invalidAmountValues = false;
    }

    notifyListeners();
  }

  // category filtering
  final Set<String> _filterCategoryIdList = {};

  Set<String> get filterCategoryIdList => _filterCategoryIdList;

  void addCategoryToFilter(String id) {
    _filterCategoryIdList.add(id);
    notifyListeners();
  }

  void removeCategoryFromFilter(String id) {
    _filterCategoryIdList.remove(id);
    notifyListeners();
  }

  // searching
  final TextEditingController _filterSearchController = TextEditingController();

  TextEditingController get filterSearchController => _filterSearchController;
  String get filterSearchText => _filterSearchController.text.toLowerCase();
}
