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
}
