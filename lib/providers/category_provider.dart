import 'package:ez_expense/storage/category_database_helper.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/utilities/search.dart';
import 'package:material_ui/material_ui.dart';

class CategoryProvider with ChangeNotifier {
  final List<Category> _categoryList = [];
  late int _nextPosition;

  Iterable<Category> get categoryList =>
      _categoryList.where((category) => !category.isDeleted);
  Iterable<Category> get historicCategoryList => _categoryList;
  Iterable<Category> get categoryListWithSpendingRatio =>
      categoryList.where((category) => category.spendingRatio != null);

  CategoryProvider() {
    _loadCategories();
  }

  void _loadCategories() async {
    _categoryList.addAll(await CategoryDatabaseHelper.loadCategories());
    _nextPosition = (_categoryList.lastOrNull?.position ?? 0) + 1;
    notifyListeners();
  }

  Iterable<Category> getFilteredCategoryList(String searchText) {
    if (searchText.isEmpty) return categoryList;
    return fuzzyWuzzySearch(
      query: searchText,
      choices: categoryList.toList(),
      getter: (category) => category.name,
    );
  }

  Category? getCategoryById(String id) {
    return _categoryList.cast<Category?>().firstWhere(
      (category) => category?.id == id,
      orElse: () => null,
    );
  }

  String addCategory({
    required String name,
    required int colorIndex,
    required int iconIndex,
    double? spendingRatio,
  }) {
    final Category newCategory = Category(
      name: name,
      position: _nextPosition++,
      colorIndex: colorIndex,
      iconIndex: iconIndex,
      spendingRatio: spendingRatio,
    );
    _categoryList.add(newCategory);

    CategoryDatabaseHelper.addCategory(newCategory);

    notifyListeners();
    return newCategory.id;
  }

  void deleteCategoryById(String id) {
    final Category? category = getCategoryById(id);

    if (category == null) return;

    category.isDeleted = true;
    category.updatedAt = DateTime.now();

    CategoryDatabaseHelper.deleteCategoryById(id, category.updatedAt);

    notifyListeners();
  }

  void editCategoryById(
    String id, {
    String? name,
    bool? spendingRatioSet,
    double? spendingRatio,
    int? colorIndex,
    int? iconIndex,
  }) {
    final Category? category = getCategoryById(id);

    if (category == null) return;

    category.name = name ?? category.name;
    category.colorIndex = colorIndex ?? category.colorIndex;
    category.iconIndex = iconIndex ?? category.iconIndex;

    if (spendingRatioSet != null) {
      if (spendingRatioSet) {
        category.spendingRatio = spendingRatio ?? category.spendingRatio;
      } else {
        category.spendingRatio = null;
      }
    }

    category.updatedAt = DateTime.now();

    CategoryDatabaseHelper.editCategoryById(id, category.toUpdateJson());

    notifyListeners();
  }

  void swapCategoriesInList(String firstId, String secondId) {
    final Category? firstCategory = getCategoryById(firstId);
    final Category? secondCategory = getCategoryById(secondId);

    if (firstCategory == null || secondCategory == null) return;

    final int firstIndex = _categoryList.indexWhere(
      (category) => category.id == firstId,
    );
    final int secondIndex = _categoryList.indexWhere(
      (category) => category.id == secondId,
    );

    _categoryList[firstIndex] = secondCategory;
    _categoryList[secondIndex] = firstCategory;

    _swapPositions(firstCategory, secondCategory);

    notifyListeners();
  }

  void _swapPositions(Category firstCategory, Category secondCategory) {
    final DateTime now = DateTime.now();

    final int firstPosition = firstCategory.position;
    final int secondPosition = secondCategory.position;

    firstCategory.position = secondPosition;
    secondCategory.position = firstPosition;

    firstCategory.updatedAt = now;
    secondCategory.updatedAt = now;

    CategoryDatabaseHelper.editCategoryById(firstCategory.id, {
      "position": firstCategory.position,
      "updatedAt": now.toIso8601String(),
    });
    CategoryDatabaseHelper.editCategoryById(secondCategory.id, {
      "position": secondCategory.position,
      "updatedAt": now.toIso8601String(),
    });
  }

  double getMaxSpendingRatioExcluding({String? id}) {
    final Category? category = id != null ? getCategoryById(id) : null;
    final double excludingValue = category?.spendingRatio ?? 0;

    return categoryList.fold(
      1 + excludingValue,
      (previousValue, category) => (category.spendingRatio != null)
          ? previousValue - category.spendingRatio!
          : previousValue,
    );
  }

  bool getCategoryExists(String? categoryId) {
    if (categoryId == null) return false;
    final Category? category = getCategoryById(categoryId);
    if (category == null) return false;
    return !category.isDeleted;
  }
}
