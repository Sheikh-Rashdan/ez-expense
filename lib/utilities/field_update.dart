class FieldUpdate<T> {
  final bool isSet;
  final T? value;

  const FieldUpdate._(this.isSet, this.value);
  const FieldUpdate.unset() : this._(false, null);
  const FieldUpdate.set(T? value) : this._(true, value);
}
