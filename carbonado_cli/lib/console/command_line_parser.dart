import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_args.dart';

// ---------------------------------------------------------------------------
// Command line parser
// ---------------------------------------------------------------------------

const _optionPrefix = '--';
const _optionValueSeparator = '=';
const _assumeYesOption = '--yes';
const _queryToken = '?';

final class ValueQuery {
  final String? name;
  final int position;

  const ValueQuery({required this.position, this.name});
}

final class CommandLine {
  final String target;
  final List<RawArgument> arguments;
  final bool assumeYes;
  final ValueQuery? query;

  const CommandLine({required this.target, required this.arguments, required this.assumeYes, this.query});
}

OpResult<CommandLine> parseCommandLine(List<String> tokens) {
  if (tokens.isEmpty) return _invalid(CliStrings.invalidArguments);

  final arguments = <RawArgument>[];
  var assumeYes = false;
  var positionalCount = 0;
  ValueQuery? query;
  var index = 1;

  while (index < tokens.length) {
    final token = tokens[index++];
    if (token == _assumeYesOption) {
      assumeYes = true;
    } else if (token == _queryToken) {
      if (query != null) return _invalid(CliStrings.multipleQueries);
      query = ValueQuery(position: positionalCount);
    } else if (!token.startsWith(_optionPrefix)) {
      arguments.add(RawArgument(value: token));
      positionalCount++;
    } else {
      final body = token.substring(_optionPrefix.length);
      final separatorAt = body.indexOf(_optionValueSeparator);
      final name = separatorAt == -1 ? body : body.substring(0, separatorAt);
      if (name.isEmpty) return _invalid(CliStrings.invalidOption(token));

      final String value;
      if (separatorAt != -1) {
        value = body.substring(separatorAt + 1);
      } else if (index < tokens.length && !tokens[index].startsWith(_optionPrefix)) {
        value = tokens[index++];
      } else {
        return _invalid(CliStrings.missingOptionValue(name));
      }

      if (value == _queryToken) {
        if (query != null) return _invalid(CliStrings.multipleQueries);
        query = ValueQuery(position: positionalCount, name: name);
      } else {
        arguments.add(RawArgument(name: name, value: value));
      }
    }
  }

  return OpResult.okData(
    CommandLine(target: tokens.first, arguments: arguments, assumeYes: assumeYes, query: query),
  );
}

OpResult<CommandLine> _invalid(String message) => OpResult.fail(code: OpErrorCode.invalidValue, message: message);
