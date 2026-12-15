import 'package:ez_expense/models/category.dart';
import 'package:material_ui/material_ui.dart';

class KCategory {
  static const String defaultName = "No Category";

  static const List<Color> colors = [
    Color(0xFFE04352), // Red
    Color(0xFFE06528), // Orange
    Color(0xFFE29E0A), // Yellow
    Color(0xFFB9BE34), // Olive
    Color(0xFF7CB342), // Limes
    Color(0xFF389E47), // Green
    Color(0xFF1B998B), // Teal
    Color(0xFF2B7DE9), // Blue
    Color(0xFF6878D6), // Periwinkle
    Color(0xFF225BB6), // Navy
    Color(0xFF8E54E9), // Purple
    Color(0xFFD337C8), // Magenta
    Color(0xFFE477A5), // Rose
    Color(0xFFD63E8A), // Pink
    Color(0xFF8090A3), // Slate
    Color(0xFF4D617C), // Gray
    Color(0xFFC77F45), // Brown
    Color(0xFFA65F3F), // Terracotta
    Color(0xFF9C8A78), // Taupe
    Color(0xFF63594F), // Walnut
  ];
  static const Color defaultColor = Color(0xFF8090A3); // Slate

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
    Category(name: "Fun", colorIndex: 13, iconIndex: 9, position: 3),
    Category(name: "Work", colorIndex: 7, iconIndex: 6, position: 4),
    Category(name: "Sports", colorIndex: 6, iconIndex: 10, position: 5),
  ];
}
