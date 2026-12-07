import 'package:ez_expense/models/expense.dart';
import 'package:intl/intl.dart';

String getExpenseGroupKey(Expense expense) {
  final int year = expense.createdAt.year;
  final int month = expense.createdAt.month;
  final String key = "$year,$month";
  return key;
}

String getLabelFromExpenseGroupKey(String key) {
  final Iterable<int> keyIter = key.split(",").map((e) => int.parse(e));
  return DateFormat("MMMM yyyy").format(DateTime(keyIter.first, keyIter.last));
}
