import 'package:ez_expense/models/expense.dart';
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

  void addExpense({
    String? id,
    required double amount,
    String? categoryId,
    String? description,
    String? merchant,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    _expenseList.add(
      Expense(
        id: id,
        amount: amount,
        categoryId: categoryId,
        description: description,
        merchant: merchant,
        createdAt: createdAt,
        updatedAt: updatedAt,
      ),
    );
    notifyListeners();
  }
}
