import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class Category {
  final String id;
  String name;
  int colorIndex;
  int iconIndex;
  int? spendingGoal;
  DateTime createdAt;
  DateTime updatedAt;

  Color get color => KCategory.colors[colorIndex];
  IconData get iconData => KCategory.icons[colorIndex];

  Category({
    String? id,
    required this.name,
    required this.colorIndex,
    required this.iconIndex,
    this.spendingGoal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? normalizeDateTime(DateTime.now()),
       updatedAt = updatedAt ?? createdAt ?? normalizeDateTime(DateTime.now()),
       id = id ?? Uuid().v4();

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json["id"] as String,
      name: json["name"] as String,
      colorIndex: (json["colorIndex"] as num).toInt(),
      iconIndex: (json["iconIndex"] as num).toInt(),
      spendingGoal: json["spendingGoal"] as int,
      createdAt: DateTime.parse(json["createdAt"] as String),
      updatedAt: DateTime.parse(json["updatedAt"] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "colorIndex": colorIndex,
      "iconIndex": iconIndex,
      "spendingGoal": spendingGoal,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }
}
