import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/models/category.dart';
import 'package:flutter/material.dart';

class CategoryProvider with ChangeNotifier {
  static final List<Category> _categoryList = [];

  List<Category> get categoryList => _categoryList;

  CategoryProvider() {
    _loadCategories();
  }

  void _loadCategories() {
    _categoryList.addAll(KCategory.defaultCategories);
    notifyListeners();
  }

  void addCategory({
    String? id,
    required String name,
    required int colorIndex,
    required int iconIndex,
    int? spendingGoal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    _categoryList.add(
      Category(
        id: id,
        name: name,
        colorIndex: colorIndex,
        iconIndex: iconIndex,
        spendingGoal: spendingGoal,
        createdAt: createdAt,
        updatedAt: updatedAt,
      ),
    );
    notifyListeners();
  }
}
