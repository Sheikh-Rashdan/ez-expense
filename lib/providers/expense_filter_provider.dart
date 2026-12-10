import 'package:ez_expense/utilities/time.dart';
import 'package:flutter/material.dart';

class ExpenseFilterProvider with ChangeNotifier {
  DateTime? _filterDateStart;
  DateTime? _filterDateEnd;

  bool get isFiltering {
    return !(filterDateStart == null && filterDateEnd == null);
  }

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
}
