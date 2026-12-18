import 'package:carbonado_domain/command/command_value.dart';

// ---------------------------------------------------------------------------
// Raw input and typed arguments
// ---------------------------------------------------------------------------

final class RawArgument {
  final String? name;
  final String value;

  const RawArgument({this.name, required this.value});
}

final class CommandArgs {
  final Map<String, CommandValue> _values;

  CommandArgs(Map<String, CommandValue> values) : _values = Map.unmodifiable(values);

  bool has(String name) => _values.containsKey(name);

  int integer(String name) => _required<IntegerValue>(name).value;

  String text(String name) => _required<TextValue>(name).value;

  bool boolean(String name) => _required<BooleanValue>(name).value;

  List<int> integerList(String name) => _required<IntegerListValue>(name).values;

  List<String> textList(String name) => _required<TextListValue>(name).values;

  int? optionalInteger(String name) => _optional<IntegerValue>(name)?.value;

  String? optionalText(String name) => _optional<TextValue>(name)?.value;

  bool? optionalBoolean(String name) => _optional<BooleanValue>(name)?.value;

  List<int>? optionalIntegerList(String name) => _optional<IntegerListValue>(name)?.values;


  T _required<T extends CommandValue>(String name) {
    final value = _optional<T>(name);
    if (value == null) throw StateError('No value bound for "$name".');
    return value;
  }

  T? _optional<T extends CommandValue>(String name) {
    final value = _values[name];
    if (value == null) return null;
    if (value is! T) throw StateError('Value "$name" is ${value.runtimeType}, not $T.');
    return value;
  }
}
