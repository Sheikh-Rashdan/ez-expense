List<String> dayAbbreviations = ["M", "T", "W", "Th", "F", "S", "Su"];

DateTime normalizeDateTime(DateTime dateTime) {
  return DateTime(dateTime.year, dateTime.month, dateTime.day);
}

DateTime? normalizeDateTimeNullable(DateTime? dateTime) {
  if (dateTime == null) return null;
  return normalizeDateTime(dateTime);
}

String getDayAbbreviation(DateTime dateTime) {
  return dayAbbreviations[dateTime.weekday - 1];
}

List<String> getLast7DaysAbbreviations() {
  DateTime today = normalizeDateTime(DateTime.now());
  return List<String>.generate(
    7,
    (daysBefore) =>
        getDayAbbreviation(today.subtract(Duration(days: 7 - daysBefore - 1))),
  );
}
