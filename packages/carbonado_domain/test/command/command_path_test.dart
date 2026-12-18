import 'package:carbonado_domain/command/command_path.dart';
import 'package:test/test.dart';

void main() {
  group('CommandPath.resolve', () {
    test('absolute path starts from the root', () {
      expect(CommandPath.root.resolve('/config/save').toString(), '/config/save');
    });

    test('relative path resolves against the current directory', () {
      expect(CommandPath(['amu']).resolve('ports/add-mic-in').toString(), '/amu/ports/add-mic-in');
    });

    test('.. goes up one directory', () {
      expect(CommandPath(['amu', 'ports']).resolve('../user').toString(), '/amu/user');
    });

    test('.. at the root stays at the root', () {
      expect(CommandPath(['amu']).resolve('..').toString(), '/');
      expect(CommandPath.root.resolve('..').isRoot, isTrue);
    });

    test('. keeps the current directory', () {
      expect(CommandPath(['amu']).resolve('.').toString(), '/amu');
    });

    test('a lone slash is the root', () {
      expect(CommandPath(['amu']).resolve('/').isRoot, isTrue);
    });

    test('repeated and trailing slashes are ignored', () {
      expect(CommandPath.root.resolve('//amu//ports/').toString(), '/amu/ports');
    });
  });

  group('isValidCommandName', () {
    test('accepts kebab-case names', () {
      expect(isValidCommandName('set-user-ptt'), isTrue);
      expect(isValidCommandName('ports'), isTrue);
    });

    test('rejects other casing, underscores and edge hyphens', () {
      expect(isValidCommandName('Bad_Name'), isFalse);
      expect(isValidCommandName('-leading'), isFalse);
      expect(isValidCommandName('trailing-'), isFalse);
      expect(isValidCommandName(''), isFalse);
    });
  });
}
