import 'package:fuzzywuzzy/fuzzywuzzy.dart';

Iterable<T> fuzzyWuzzySearch<T>({
  required String query,
  required List<T> choices,
  int? limit,
  int cutoff = 50,
  sorted = true,
  String Function(T)? getter,
}) {
  assert(sorted || limit == null);

  if (limit != null) {
    return extractTop(
      query: query,
      choices: choices.toList(),
      limit: limit,
      cutoff: cutoff,
      getter: getter,
    ).map((obj) => obj.choice);
  }
  if (sorted) {
    return extractAllSorted(
      query: query,
      choices: choices.toList(),
      cutoff: cutoff,
      getter: getter,
    ).map((obj) => obj.choice);
  }
  return extractAll(
    query: query,
    choices: choices.toList(),
    cutoff: cutoff,
    getter: getter,
  ).map((obj) => obj.choice);
}
