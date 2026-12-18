import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/command_line_tokenizer.dart';
import 'package:test/test.dart';

void main() {
  test('splits words and keeps quoted text together', () {
    final result = tokenizeCommandLine('cd "my dir" \'a b\'');

    expect(result.data, ['cd', 'my dir', 'a b']);
  });

  test('keeps backslashes in paths, quoted or not', () {
    final result = tokenizeCommandLine(r'config/open C:\cfg\a.json "C:\My Files\" aaaa\aaa\aaa\');

    expect(result.data, ['config/open', r'C:\cfg\a.json', r'C:\My Files\', r'aaaa\aaa\aaa\']);
  });

  test('reports an unclosed quote', () {
    final result = tokenizeCommandLine('cd "open');

    expect(result.ok, isFalse);
  });

  test('parses named, positional, --yes and ? tokens', () {
    final tokens = tokenizeCommandLine('add-mic-in 4 --speed=low --yes ?');
    final line = parseCommandLine(tokens.data!).data!;

    expect(line.target, 'add-mic-in');
    expect(line.arguments.map((argument) => argument.value), ['4', 'low']);
    expect(line.arguments.last.name, 'speed');
    expect(line.assumeYes, isTrue);
    expect(line.query?.position, 1);
  });

  test('rejects a named option without a value', () {
    final tokens = tokenizeCommandLine('set --speed');

    expect(parseCommandLine(tokens.data!).ok, isFalse);
  });
}
