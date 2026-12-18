import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_args.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_value.dart';
import 'package:carbonado_domain/strings/strings.dart';

// ---------------------------------------------------------------------------
// Binding
// ---------------------------------------------------------------------------

const _trueWords = {'true', 'yes', 'on', '1'};
const _falseWords = {'false', 'no', 'off', '0'};
const _listSeparator = ',';

OpResult<CommandArgs> bindCommandArgs(List<CommandParam> params, List<RawArgument> raw) {
  try {
    return OpResult.okData(CommandArgs(_bind(params, raw)));
  } on _ArgumentFailure catch (failure) {
    return OpResult.fail(code: OpErrorCode.invalidValue, message: failure.message);
  }
}

Map<String, CommandValue> _bind(List<CommandParam> params, List<RawArgument> raw) {
  final paramsByName = {for (final param in params) param.name: param};
  final values = <String, CommandValue>{};
  final positional = <String>[];

  for (final argument in raw) {
    final name = argument.name;
    if (name == null) {
      positional.add(argument.value);
      continue;
    }
    final param = paramsByName[name];
    if (param == null) throw _ArgumentFailure(CommandStrings.unknownParameter(name));
    if (values.containsKey(name)) throw _ArgumentFailure(CommandStrings.duplicateParameter(name));
    values[name] = _parse(param, argument.value);
  }

  final freeParams = params.where((param) => !values.containsKey(param.name)).toList(growable: false);
  if (positional.length > freeParams.length) {
    throw _ArgumentFailure(CommandStrings.tooManyArguments(freeParams.length));
  }
  for (var index = 0; index < positional.length; index++) {
    values[freeParams[index].name] = _parse(freeParams[index], positional[index]);
  }

  for (final param in params) {
    if (param.isRequired && !values.containsKey(param.name)) {
      throw _ArgumentFailure(CommandStrings.missingArgument(param.name));
    }
  }
  return values;
}

CommandValue _parse(CommandParam param, String input) {
  final trimmed = input.trim();
  switch (param.type) {
    case CommandParamType.integer:
      return IntegerValue(_parseInteger(param, trimmed));
    case CommandParamType.text:
      return TextValue(input);
    case CommandParamType.boolean:
      return BooleanValue(_parseBoolean(param, trimmed));
    case CommandParamType.choice:
      final validValues = param.validValues;
      if (!validValues.contains(input)) {
        throw _ArgumentFailure(CommandStrings.unknownChoice(param.name, input, validValues));
      }
      return TextValue(input);
    case CommandParamType.choiceList:
      {
        final items = _splitList(param, trimmed);
        final listValues = param.validValues;
        for (final item in items) {
          if (!listValues.contains(item)) {
            throw _ArgumentFailure(CommandStrings.unknownChoice(param.name, item, listValues));
          }
        }
        return TextListValue(items);
      }
    case CommandParamType.integerList:
      return IntegerListValue([for (final item in _splitList(param, trimmed)) _parseInteger(param, item)]);
    case CommandParamType.textList:
      return TextListValue(_splitList(param, trimmed));
    case CommandParamType.inputFile:
    case CommandParamType.outputFile:
      if (trimmed.isEmpty) throw _ArgumentFailure(CommandStrings.emptyPath(param.name));
      return TextValue(trimmed);
  }
}

int _parseInteger(CommandParam param, String input) {
  final number = int.tryParse(input);
  if (number == null) throw _wrongType(param);
  return number;
}

bool _parseBoolean(CommandParam param, String input) {
  final word = input.toLowerCase();
  if (_trueWords.contains(word)) return true;
  if (_falseWords.contains(word)) return false;
  throw _wrongType(param);
}

List<String> _splitList(CommandParam param, String input) {
  if (input.isEmpty) return const [];
  final items = input.split(_listSeparator).map((item) => item.trim()).toList(growable: false);
  if (items.any((item) => item.isEmpty)) throw _wrongType(param);
  return items;
}

_ArgumentFailure _wrongType(CommandParam param) =>
    _ArgumentFailure(CommandStrings.wrongType(param.name, CommandStrings.paramTypeLabel(param.type)));

final class _ArgumentFailure implements Exception {
  final String message;

  const _ArgumentFailure(this.message);
}
