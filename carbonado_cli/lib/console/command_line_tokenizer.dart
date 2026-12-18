import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';

// ---------------------------------------------------------------------------
// Command line tokenizer
// ---------------------------------------------------------------------------

const _singleQuote = "'";
const _doubleQuote = '"';
const _space = ' ';
const _tab = '\t';

OpResult<List<String>> tokenizeCommandLine(String line) {
  final tokens = <String>[];
  final current = StringBuffer();
  var hasToken = false;
  String? openQuote;

  for (final char in line.split('')) {
    if (openQuote != null) {
      if (char == openQuote) {
        openQuote = null;
      } else {
        current.write(char);
      }
    } else if (char == _singleQuote || char == _doubleQuote) {
      openQuote = char;
      hasToken = true;
    } else if (char == _space || char == _tab) {
      if (hasToken) {
        tokens.add(current.toString());
        current.clear();
        hasToken = false;
      }
    } else {
      current.write(char);
      hasToken = true;
    }
  }

  if (openQuote != null) {
    return OpResult.fail(code: OpErrorCode.invalidValue, message: CliStrings.unterminatedQuote);
  }
  if (hasToken) tokens.add(current.toString());
  return OpResult.okData(tokens);
}
