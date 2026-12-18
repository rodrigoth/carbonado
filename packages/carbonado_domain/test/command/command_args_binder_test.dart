import 'package:carbonado_domain/command/command_args.dart';
import 'package:carbonado_domain/command/command_args_binder.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:test/test.dart';

const _params = [
  CommandParam.integer(name: 'port', description: 'Port'),
  CommandParam.choice(name: 'mode', description: 'Mode', choices: ['a', 'b']),
  CommandParam.boolean(name: 'on', description: 'On', isRequired: false),
  CommandParam.integerList(name: 'ids', description: 'Ids', isRequired: false),
];

CommandArgs _bindOk(List<RawArgument> raw) {
  final result = bindCommandArgs(_params, raw);
  expect(result.ok, isTrue, reason: result.message);
  return result.data!;
}

String _bindFailMessage(List<RawArgument> raw) {
  final result = bindCommandArgs(_params, raw);
  expect(result.ok, isFalse);
  return result.message!;
}

void main() {
  group('bindCommandArgs', () {
    test('binds positional values in declaration order', () {
      final args = _bindOk([const RawArgument(value: '3'), const RawArgument(value: 'b')]);

      expect(args.integer('port'), 3);
      expect(args.text('mode'), 'b');
      expect(args.has('on'), isFalse);
    });

    test('binds named values first and fills the rest positionally', () {
      final args = _bindOk([
        const RawArgument(name: 'mode', value: 'a'),
        const RawArgument(value: '7'),
      ]);

      expect(args.integer('port'), 7);
      expect(args.text('mode'), 'a');
    });

    test('parses integer lists and booleans', () {
      final args = _bindOk([
        const RawArgument(name: 'ids', value: '1, 2,3'),
        const RawArgument(value: '5'),
        const RawArgument(value: 'a'),
        const RawArgument(name: 'on', value: 'off'),
      ]);

      expect(args.integerList('ids'), [1, 2, 3]);
      expect(args.optionalBoolean('on'), isFalse);
    });

    test('accepts the boolean spellings yes/no/on/off/1/0 case-insensitively', () {
      expect(_bindOk([const RawArgument(name: 'on', value: 'YES'), const RawArgument(value: '1'), const RawArgument(value: 'a')]).optionalBoolean('on'), isTrue);
      expect(_bindOk([const RawArgument(name: 'on', value: '0'), const RawArgument(value: '1'), const RawArgument(value: 'a')]).optionalBoolean('on'), isFalse);
    });

    test('reports a missing required argument', () {
      expect(_bindFailMessage([const RawArgument(value: '3')]), 'Missing argument "mode".');
    });

    test('reports a wrongly typed integer', () {
      expect(
        _bindFailMessage([const RawArgument(value: 'abc'), const RawArgument(value: 'a')]),
        'Parameter "port" expects an integer.',
      );
    });

    test('reports a wrongly typed boolean', () {
      expect(
        _bindFailMessage([
          const RawArgument(name: 'on', value: 'x'),
          const RawArgument(value: '1'),
          const RawArgument(value: 'a'),
        ]),
        'Parameter "on" expects true or false.',
      );
    });

    test('rejects an empty item in an integer list', () {
      expect(
        _bindFailMessage([
          const RawArgument(name: 'ids', value: '1,,2'),
          const RawArgument(value: '1'),
          const RawArgument(value: 'a'),
        ]),
        'Parameter "ids" expects a comma-separated list of integers.',
      );
    });

    test('reports an unknown choice and lists the valid values', () {
      expect(
        _bindFailMessage([const RawArgument(value: '1'), const RawArgument(value: 'z')]),
        'Parameter "mode": "z" is not one of a, b.',
      );
    });

    test('reports an unknown parameter name', () {
      expect(
        _bindFailMessage([
          const RawArgument(value: '1'),
          const RawArgument(value: 'a'),
          const RawArgument(name: 'nope', value: '1'),
        ]),
        'Unknown parameter "nope".',
      );
    });

    test('reports a parameter given twice', () {
      expect(
        _bindFailMessage([
          const RawArgument(name: 'port', value: '1'),
          const RawArgument(name: 'port', value: '2'),
          const RawArgument(value: 'a'),
        ]),
        'Parameter "port" is given more than once.',
      );
    });

    test('reports too many positional arguments', () {
      expect(
        _bindFailMessage([
          const RawArgument(value: '1'),
          const RawArgument(value: 'a'),
          const RawArgument(value: 'yes'),
          const RawArgument(value: '1,2'),
          const RawArgument(value: 'x'),
        ]),
        'Too many arguments, at most 4 expected.',
      );
    });

    test('rejects an empty file path', () {
      const fileParams = [CommandParam.inputFile(name: 'file', description: 'File')];
      final result = bindCommandArgs(fileParams, [const RawArgument(value: '  ')]);

      expect(result.ok, isFalse);
      expect(result.message, 'Parameter "file" needs a file path.');
    });
  });
}
