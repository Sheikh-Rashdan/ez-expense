import 'package:fuzzywuzzy/fuzzywuzzy.dart';

Iterable<T> fuzzyWuzzySearch<T>({
  required String query,
  required List<T> choices,
  int? limit,
  int cutoff = 50,
  String Function(T)? getter,
}) {
  if (limit != null) {
    return extractTop(
      query: query,
      choices: choices.toList(),
      limit: limit,
      cutoff: cutoff,
      getter: getter,
    ).map((obj) => obj.choice);
  }
  return extractAllSorted(
    query: query,
    choices: choices.toList(),
    cutoff: cutoff,
    getter: getter,
  ).map((obj) => obj.choice);
}
