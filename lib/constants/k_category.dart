import 'package:ez_expense/models/category.dart';
import 'package:material_ui/material_ui.dart';

class KCategory {
  static const String defaultName = "No Category";

  static const List<Color> colors = [
    Color(0xFFCF5361),
    Color(0xFFD47B43),
    Color(0xFFC49B36),
    Color(0xFFA9AC46),
    Color(0xFF79A64C),
    Color(0xFF499B59),
    Color(0xFF329D91),
    Color(0xFF468AC5),
    Color(0xFF687BC5),
    Color(0xFF9063B6),
    Color(0xFFC36B92),
    Color(0xFFAA5278),
    Color(0xFFA77C6B),
    Color(0xFFB58350),
    Color(0xFF8C9C60),
    Color(0xFFB5A05B),
    Color(0xFF529C79),
    Color(0xFF499EAE),
    Color(0xFF8090A3),
    Color(0xFF6489B4),
  ];
  static const Color defaultColor = Color(0xFF8090A3);

  static const List<IconData> icons = [
    Icons.lunch_dining_rounded,
    Icons.home_rounded,
    Icons.storefront_rounded,
    Icons.shopping_cart_rounded,
    Icons.commute_rounded,
    Icons.favorite_rounded,
    Icons.work_rounded,
    Icons.construction_rounded,
    Icons.receipt_long_rounded,
    Icons.emoji_emotions_rounded,
    Icons.sports_tennis_rounded,
    Icons.emoji_objects_rounded,
    Icons.pets_rounded,
    Icons.celebration_rounded,
    Icons.inventory_2_rounded,
    Icons.star_rounded,
    Icons.medical_services_rounded,
    Icons.checkroom_rounded,
    Icons.groups_rounded,
    Icons.coffee_rounded,
    Icons.phone_android_rounded,
    Icons.fitness_center_rounded,
    Icons.sell_rounded,
    Icons.credit_card_rounded,
    Icons.menu_book_rounded,
    Icons.receipt_rounded,
  ];
  static const IconData defaultIconData = Icons.inventory_2_rounded;

  static final List<Category> defaultCategories = [
    Category(name: "Food", colorIndex: 0, iconIndex: 0, position: 0),
    Category(name: "Travel", colorIndex: 2, iconIndex: 4, position: 1),
    Category(name: "Groceries", colorIndex: 5, iconIndex: 2, position: 2),
    Category(name: "Fun", colorIndex: 10, iconIndex: 9, position: 3),
    Category(name: "Work", colorIndex: 7, iconIndex: 6, position: 4),
    Category(name: "Sports", colorIndex: 6, iconIndex: 10, position: 5),
  ];
}
