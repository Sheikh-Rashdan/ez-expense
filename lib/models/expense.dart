import 'dart:convert';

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
       updatedAt = updatedAt ?? createdAt ?? DateTime.now(),
       id = id ?? Uuid().v4();

  String get createdAtDDMMYY => DateFormat("dd-MM-yy").format(createdAt);

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json["id"] as String,
      amount: (json["amount"] as num).toDouble(),
      categoryId: json["categoryId"] as String?,
      description: json["description"] as String?,
      merchant: json["merchant"] as String?,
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

  Map<String, dynamic> toUpdateJson() {
    return toJson()..remove("id");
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

  factory ExpenseUpdate.fromJson(Map<String, dynamic> json) {
    final double? amount = (json["amount"] as num?)?.toDouble();
    final String? categoryId = json["categoryId"] as String?;
    final String? description = json["description"] as String?;
    final String? merchant = json["merchant"] as String?;

    return ExpenseUpdate(
      amount: amount != null ? FieldUpdate.set(amount) : FieldUpdate.unset(),
      categoryId: categoryId != null
          ? FieldUpdate.set(categoryId)
          : FieldUpdate.unset(),
      description: description != null
          ? FieldUpdate.set(description)
          : FieldUpdate.unset(),
      merchant: merchant != null
          ? FieldUpdate.set(merchant)
          : FieldUpdate.unset(),
    );
  }

  Map<String, dynamic> toJson() {
    final Object matchObject = Object();
    return {
      "amount": amount.isSet ? amount.value : matchObject,
      "categoryId": categoryId.isSet ? categoryId.value : matchObject,
      "description": description.isSet ? description.value : matchObject,
      "merchant": merchant.isSet ? merchant.value : matchObject,
      "createdAt": createdAt.isSet
          ? createdAt.value?.toIso8601String()
          : matchObject,
    }..removeWhere((key, value) => value == matchObject);
  }

  ExpenseUpdate copyWith({
    FieldUpdate<double>? amount,
    FieldUpdate<String>? categoryId,
    FieldUpdate<String>? description,
    FieldUpdate<String>? merchant,
    FieldUpdate<DateTime>? createdAt,
  }) {
    return ExpenseUpdate(
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      merchant: merchant ?? this.merchant,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ExpenseTemplate {
  final String id;
  String name;
  ExpenseUpdate expenseUpdate;
  DateTime updatedAt;
  int timesUsed;

  ExpenseTemplate({
    String? id,
    required this.name,
    required this.expenseUpdate,
    this.timesUsed = 0,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now(),
       id = id ?? Uuid().v4();

  factory ExpenseTemplate.fromJson(Map<String, dynamic> json) {
    return ExpenseTemplate(
      id: json["id"] as String,
      name: json["name"] as String,
      expenseUpdate: ExpenseUpdate.fromJson(
        jsonDecode(json["expenseUpdate"] as String),
      ),
      timesUsed: json["timesUsed"] as int,
      updatedAt: DateTime.parse(json["updatedAt"] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "expenseUpdate": jsonEncode(expenseUpdate.toJson()),
      "timesUsed": timesUsed,
      "updatedAt": updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return toJson()..remove("id");
  }
}
