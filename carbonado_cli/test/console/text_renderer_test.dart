import 'package:carbonado_cli/console/text_renderer.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:test/test.dart';

void main() {
  test('prints a header, an underline and one row per entry', () {
    final lines = renderListing(const [
      ListingEntry(name: 'ports', label: 'Ports', isDirectory: true),
      ListingEntry(name: 'add-mic-in', label: 'Add mic in port', isDirectory: false),
    ], width: 120);

    expect(lines, [
      '',
      'Name        Description',
      '----------  ---------------',
      'ports/      Ports',
      'add-mic-in  Add mic in port',
      '',
    ]);
  });

  test('prints nothing for an empty listing', () {
    expect(renderListing(const [], width: 120), isEmpty);
  });

  test('keeps a table unchanged when it fits the width', () {
    final lines = renderOutput(
      TableOutput(columns: const ['A', 'B'], rows: [CommandTableRow(const ['x', 'y'])]),
      width: 80,
    );

    expect(lines, ['', 'A  B', '-  -', 'x  y', '']);
  });

  test('wraps a long last cell inside its own column', () {
    final lines = renderOutput(
      TableOutput(columns: const ['Name', 'Value'], rows: [CommandTableRow(const ['key', 'alpha beta gamma delta'])]),
      width: 20,
    );

    expect(lines, ['', 'Name  Value', '${'-' * 4}  ${'-' * 14}', 'key   alpha beta', '      gamma delta', '']);
  });

  test('shares the width between two long columns', () {
    final lines = renderOutput(
      TableOutput(
        columns: const ['A', 'B'],
        rows: [CommandTableRow(const ['aaaa bbbb cccc', 'dddd eeee ffff'])],
      ),
      width: 20,
    );

    expect(lines, [
      '',
      'A${' ' * 10}B',
      '${'-' * 9}  ${'-' * 9}',
      'aaaa bbbb  dddd eeee',
      'cccc${' ' * 7}ffff',
      '',
    ]);
  });

  test('keeps the line breaks of a cell inside its own column', () {
    final lines = renderOutput(
      TableOutput(columns: const ['Name', 'Value'], rows: [CommandTableRow(const ['key', 'alpha\n\nbeta'])]),
      width: 80,
    );

    expect(lines, ['', 'Name  Value', '----  -----', 'key   alpha', '', '      beta', '']);
  });

  test('removes the control characters of a cell', () {
    final lines = renderOutput(
      TableOutput(columns: const ['A'], rows: [CommandTableRow(const ['\x1B[2Jone\r\x07 two\x9B'])]),
      width: 80,
    );

    expect(lines, ['', 'A', '-' * 10, '[2Jone two', '']);
  });

  test('splits a word longer than its column', () {
    final lines = renderOutput(
      TableOutput(columns: const ['A', 'Value'], rows: [CommandTableRow(const ['x', 'abcdefghijklmnop'])]),
      width: 10,
    );

    expect(lines, ['', 'A  Value', '-  -------', 'x  abcdefg', '   hijklmn', '   op', '']);
  });

  test('separates rows with a blank line only when a row wraps', () {
    final lines = renderOutput(
      TableOutput(
        columns: const ['A', 'B'],
        rows: [
          CommandTableRow(const ['x', 'short']),
          CommandTableRow(const ['y', 'aaaa bbbb cccc']),
        ],
      ),
      width: 12,
    );

    expect(lines, ['', 'A  B', '-  ---------', 'x  short', '', 'y  aaaa bbbb', '   cccc', '']);
  });

  test('wraps the note of a table under its rows', () {
    final lines = renderOutput(
      TableOutput(
        columns: const ['A', 'B'],
        rows: [
          CommandTableRow(const ['x', 'short']),
        ],
        note: 'one two three',
      ),
      width: 8,
    );

    expect(lines, ['', 'A  B', '-  -----', 'x  short', '', 'one two', 'three', '']);
  });

  test('renders a message as a Result row in a Field and Value table', () {
    final lines = renderMessage('Cannot remove AMU.', width: 120);

    expect(lines, ['', 'Field   Value', '------  ------------------', 'Result  Cannot remove AMU.', '']);
  });
}
