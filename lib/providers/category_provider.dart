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
    // MARK: temp
    _categoryList.addAll(KCategory.defaultCategories);
    notifyListeners();
  }

  String addCategory({
    String? id,
    required String name,
    required int colorIndex,
    required int iconIndex,
    int? spendingGoal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final Category newCategory = Category(
      id: id,
      name: name,
      colorIndex: colorIndex,
      iconIndex: iconIndex,
      spendingGoal: spendingGoal,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
    _categoryList.add(newCategory);
    notifyListeners();
    return newCategory.id;
  }

  Category? getCategoryById(String id) {
    return _categoryList.cast<Category?>().firstWhere(
      (category) => category?.id == id,
      orElse: () => null,
    );
  }
}
