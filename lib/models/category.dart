import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class Category {
  final String id;
  int position;
  String name;
  int colorIndex;
  int iconIndex;
  double? spendingRatio;
  bool isDeleted;
  DateTime createdAt;
  DateTime updatedAt;

  Color get color => KCategory.colors[colorIndex];
  IconData get iconData => KCategory.icons[iconIndex];

  Category({
    String? id,
    required this.position,
    required this.name,
    required this.colorIndex,
    required this.iconIndex,
    this.spendingRatio,
    this.isDeleted = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? normalizeDateTime(DateTime.now()),
       updatedAt = updatedAt ?? createdAt ?? DateTime.now(),
       id = id ?? Uuid().v4();

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json["id"] as String,
      position: json["position"] as int,
      name: json["name"] as String,
      colorIndex: json["colorIndex"] as int,
      iconIndex: json["iconIndex"] as int,
      spendingRatio: (json["spendingRatio"] as num?)?.toDouble(),
      isDeleted: (json["isDeleted"] as int) == 1 ? true : false,
      createdAt: DateTime.parse(json["createdAt"] as String),
      updatedAt: DateTime.parse(json["updatedAt"] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "position": position,
      "name": name,
      "colorIndex": colorIndex,
      "iconIndex": iconIndex,
      "spendingRatio": spendingRatio,
      "isDeleted": isDeleted ? 1 : 0,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      "name": name,
      "colorIndex": colorIndex,
      "iconIndex": iconIndex,
      "spendingRatio": spendingRatio,
      "updatedAt": updatedAt.toIso8601String(),
    };
  }
}
