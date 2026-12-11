import 'package:intl/intl.dart';

String formatCurrency(num amount) {
  bool isWholeNumber = (amount * 100).round() % 100 == 0;
  return NumberFormat.currency(
    locale: "en_IN",
    symbol: "₹",
    decimalDigits: isWholeNumber ? 0 : 2,
  ).format(amount);
}

String formatCurrencyNoSymbol(num amount) {
  String formattedCurrency = formatCurrency(amount);
  return formattedCurrency.substring(1);
}

num truncateDoubleIfIntegral(num amount) {
  return amount.toInt() == amount ? amount.toInt() : amount;
}
