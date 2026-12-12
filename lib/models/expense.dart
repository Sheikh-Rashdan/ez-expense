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
    return {
      "amount": amount,
      "categoryId": categoryId,
      "description": description,
      "merchant": merchant,
      // createdAt field is not saved on purpose
    };
  }
}

class ExpenseTemplate {
  final String id;
  String name;
  ExpenseUpdate expenseUpdate;
  DateTime updatedAt;

  ExpenseTemplate({
    String? id,
    required this.name,
    required this.expenseUpdate,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now(),
       id = id ?? Uuid().v4();

  factory ExpenseTemplate.fromJson(Map<String, dynamic> json) {
    final double? amount = (json["amount"] as num?)?.toDouble();
    final String? categoryId = json["categoryId"] as String?;
    final String? description = json["description"] as String?;
    final String? merchant = json["merchant"] as String?;

    final ExpenseUpdate expenseUpdate = ExpenseUpdate(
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

    return ExpenseTemplate(
      id: json["id"] as String,
      name: json["name"] as String,
      expenseUpdate: expenseUpdate,
      updatedAt: DateTime.parse(json["updatedAt"] as String),
    );
  }

  Map<String, dynamic> toJson() {
    final double? amount = expenseUpdate.amount.value;
    final String? categoryId = expenseUpdate.categoryId.value;
    final String? description = expenseUpdate.description.value;
    final String? merchant = expenseUpdate.merchant.value;

    return {
      "id": id,
      "name": name,
      "amount": amount,
      "categoryId": categoryId,
      "description": description,
      "merchant": merchant,
      "updatedAt": updatedAt.toIso8601String(),
    };
  }
}
