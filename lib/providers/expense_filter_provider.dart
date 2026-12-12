import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:flutter/material.dart';

class ExpenseFilterProvider with ChangeNotifier {
  final ExpenseProvider expenseProvider;

  ExpenseFilterProvider(this.expenseProvider);

  final List<String> _selectedExpenseIdList = [];

  DateTime? _filterDateStart;
  DateTime? _filterDateEnd;

  final TextEditingController _filterAmountStartController =
      TextEditingController();
  final TextEditingController _filterAmountEndController =
      TextEditingController();
  bool _invalidAmountValues = false;

  List<String> get selectedExpenseIdList {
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
              ),
        )
        .map((expense) => expense!.id)
        .toList();
  }

  bool get isFiltering {
    return [
      filterDateStart,
      filterDateEnd,
      filterAmountStartValue,
      filterAmountEndValue,
    ].any((value) => value != null);
  }

  DateTime? get filterDateStart => _filterDateStart;
  DateTime? get filterDateEnd => _filterDateEnd;

  TextEditingController get filterAmountStartController =>
      _filterAmountStartController;
  TextEditingController get filterAmountEndController =>
      _filterAmountEndController;
  double? get filterAmountStartValue =>
      double.tryParse(filterAmountStartController.text.trim());
  double? get filterAmountEndValue =>
      double.tryParse(filterAmountEndController.text.trim());
  bool get invalidAmountValues => _invalidAmountValues;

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

  void clearAllFilters() {
    filterDateStart = null;
    filterDateEnd = null;
    filterAmountStartController.text = "";
    filterAmountEndController.text = "";

    notifyListeners();
  }

  void _verifyDateFilters() {
    if (_filterDateStart == null || _filterDateEnd == null) return;
    if (_filterDateStart!.isBefore(_filterDateEnd!)) return;

    final filterDateStartCopy = _filterDateStart?.copyWith();
    _filterDateStart = _filterDateEnd?.copyWith();
    _filterDateEnd = filterDateStartCopy;
  }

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
}
