import 'package:ez_expense/constants/k_category.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class Category {
  final String id;
  int position;
  String name;
  int colorIndex;
  int iconIndex;
  double? spendingRatio;
  bool isHidden;

  Color get color => KCategory.colors[colorIndex];
  IconData get iconData => KCategory.icons[iconIndex];

  Category({
    String? id,
    required this.position,
    required this.name,
    required this.colorIndex,
    required this.iconIndex,
    this.spendingRatio,
    this.isHidden = false,
  }) : id = id ?? Uuid().v4();

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json["id"] as String,
      position: json["position"] as int,
      name: json["name"] as String,
      colorIndex: json["colorIndex"] as int,
      iconIndex: json["iconIndex"] as int,
      spendingRatio: (json["spendingRatio"] as num?)?.toDouble(),
      isHidden: (json["isHidden"] as int) == 1 ? true : false,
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
      "isHidden": isHidden ? 1 : 0,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      "name": name,
      "colorIndex": colorIndex,
      "iconIndex": iconIndex,
      "spendingRatio": spendingRatio,
    };
  }
}
