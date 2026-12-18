// ---------------------------------------------------------------------------
// Typed argument values
// ---------------------------------------------------------------------------

sealed class CommandValue {
  const CommandValue();
}

final class IntegerValue extends CommandValue {
  final int value;

  const IntegerValue(this.value);
}

final class TextValue extends CommandValue {
  final String value;

  const TextValue(this.value);
}

final class BooleanValue extends CommandValue {
  final bool value;

  const BooleanValue(this.value);
}

final class IntegerListValue extends CommandValue {
  final List<int> values;

  IntegerListValue(List<int> values) : values = List.unmodifiable(values);
}

final class TextListValue extends CommandValue {
  final List<String> values;

  TextListValue(List<String> values) : values = List.unmodifiable(values);
}
