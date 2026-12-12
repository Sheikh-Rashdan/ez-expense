import 'package:ez_expense/models/expense.dart';
import 'package:flutter/material.dart';

class ExpenseTemplateProvider with ChangeNotifier {
  final List<ExpenseTemplate> _expenseTemplateList = [];

  List<ExpenseTemplate> get expenseTemplateList => _expenseTemplateList;

  ExpenseTemplate? getExpenseTemplateById(String id) {
    return _expenseTemplateList.cast<ExpenseTemplate?>().firstWhere(
      (expenseTemplate) => expenseTemplate?.id == id,
      orElse: () => null,
    );
  }
}
