import 'package:intl/intl.dart';

String formatCurrency(double amount) {
  bool isWholeNumber = (amount * 100).round() % 100 == 0;
  return NumberFormat.currency(
    locale: "en_IN",
    symbol: "₹",
    decimalDigits: isWholeNumber ? 0 : 2,
  ).format(amount);
}
