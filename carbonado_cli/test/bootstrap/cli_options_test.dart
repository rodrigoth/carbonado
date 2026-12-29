import 'package:carbonado_cli/bootstrap/cli_options.dart';
import 'package:test/test.dart';

void main() {
  test('reads script and token file', () {
    final options = parseCliOptions(['--script', 'run.txt', '--token-file=agent.token']).data!;

    expect(options.scriptPath, 'run.txt');
    expect(options.tokenFile, 'agent.token');
  });

  test('reads the demo option', () {
    expect(parseCliOptions(['--demo']).data!.demo, isTrue);
    expect(parseCliOptions([]).data!.demo, isFalse);
  });

  test('rejects the removed password option', () {
    expect(parseCliOptions(['--password=secret']).ok, isFalse);
  });

  test('rejects an unknown option', () {
    expect(parseCliOptions(['--continue-on-error']).ok, isFalse);
  });

  test('rejects a positional argument', () {
    expect(parseCliOptions(['device', 'list']).ok, isFalse);
  });

  test('reads the join options', () {
    final join = parseCliOptions(['--join', 'https://nas/carbonado', '--join-user', 'ada']).data!.join!;

    expect(join.address, 'https://nas/carbonado');
    expect(join.user, 'ada');
    expect(join.certificate, isNull);
  });

  test('reads the restore option', () {
    expect(parseCliOptions(['--restore', 'one.backup']).data!.restorePath, 'one.backup');
    expect(parseCliOptions([]).data!.restorePath, isNull);
  });

  test('rejects --join without --join-user', () {
    expect(parseCliOptions(['--join', 'https://nas/carbonado']).ok, isFalse);
  });
}
