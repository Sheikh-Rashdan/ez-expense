String getPlaceholders(int length) {
  return List.filled(length, "?").join(", ");
}
