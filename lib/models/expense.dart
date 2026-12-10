import 'package:ez_expense/utilities/time.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:ez_expense/utilities/field_update.dart';

class Expense {
  final String id;
  double amount;
  String? categoryId;
  String? description;
  String? merchant;
  DateTime createdAt;
  DateTime updatedAt;

  Expense({
    String? id,
    required this.amount,
    this.categoryId,
    this.merchant,
    this.description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? normalizeDateTime(DateTime.now()),
       updatedAt = updatedAt ?? createdAt ?? normalizeDateTime(DateTime.now()),
       id = id ?? Uuid().v4();

  String get createdAtDDMMYY => DateFormat("dd-MM-yy").format(createdAt);

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json["id"] as String,
      amount: (json["amount"] as num).toDouble(),
      categoryId: json["categoryId"] as String?,
      description: json["description"] as String?,
      merchant: json["merchant"] as String,
      createdAt: DateTime.parse(json["createdAt"] as String),
      updatedAt: DateTime.parse(json["updatedAt"] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "amount": amount,
      "categoryId": categoryId,
      "description": description,
      "merchant": merchant,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }
}

class ExpenseUpdate {
  final FieldUpdate<double> amount;
  final FieldUpdate<String> categoryId;
  final FieldUpdate<String> description;
  final FieldUpdate<String> merchant;
  final FieldUpdate<DateTime> createdAt;

  const ExpenseUpdate({
    this.amount = const FieldUpdate.unset(),
    this.categoryId = const FieldUpdate.unset(),
    this.description = const FieldUpdate.unset(),
    this.merchant = const FieldUpdate.unset(),
    this.createdAt = const FieldUpdate.unset(),
  });
}
