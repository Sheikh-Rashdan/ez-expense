import 'package:ez_expense/utilities/time.dart';
import 'package:flutter/material.dart';

class ExpenseFilterProvider with ChangeNotifier {
  DateTime? _filterDateStart;
  DateTime? _filterDateEnd;

  final TextEditingController _filterAmountStartController =
      TextEditingController();
  final TextEditingController _filterAmountEndController =
      TextEditingController();
  bool _invalidAmountValues = false;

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
}
