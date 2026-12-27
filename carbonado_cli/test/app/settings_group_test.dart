import 'package:test/test.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/app/settings/settings_group.dart';
import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/command_line_tokenizer.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/dto/app_currency.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

final class _Access implements CommandAccess {
  @override
  bool hasOption(String optionId) => true;

  @override
  bool get hasOpenConfig => true;
}

final class _Yes implements CommandConfirmation {
  @override
  Future<bool> confirm(CommandDescriptor command) async => true;
}

final class _Unused implements CommandProgress, CommandFiles {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

// ---------------------------------------------------------------------------
// Settings group test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late CommandRunner runner;

  setUp(() {
    store = LocalStore.inMemory();
    final unused = _Unused();
    runner = CommandRunner(
      registry: CommandRegistry.build(
        core: [
          buildSettingsGroup(settings: SettingsService(store, log)),
        ],
      ),
      access: _Access(),
      context: CommandContext(progress: unused, files: unused),
      log: log,
    );
  });

  tearDown(() => store.close());

  Future<CommandRunResult> run(String line) {
    final command = parseCommandLine(tokenizeCommandLine(line).data!).data!;
    return runner.run(CommandPath.root.resolve(command.target), command.arguments, _Yes());
  }

  test('auto-logoff saves the minutes and refuses values out of range', () async {
    final set = await run('/settings/auto-logoff 25');
    expect(set.status, CommandRunStatus.ok, reason: set.message);

    final refused = await run('/settings/auto-logoff 500');
    expect(refused.status, isNot(CommandRunStatus.ok));
    expect(SettingsService(store, log).autoLogoffMinutes, 25);
  });

  test('import-suggestions turns the suggestions on and off', () async {
    final on = await run('/settings/import-suggestions true');
    expect(on.status, CommandRunStatus.ok, reason: on.message);
    expect(SettingsService(store, log).importSuggestions, isTrue);

    await run('/settings/import-suggestions false');
    expect(SettingsService(store, log).importSuggestions, isFalse);
  });

  test('currency saves the code and refuses an unknown one', () async {
    final set = await run('/settings/currency BRL');
    expect(set.status, CommandRunStatus.ok, reason: set.message);

    final refused = await run('/settings/currency XYZ');
    expect(refused.status, isNot(CommandRunStatus.ok));
    expect(SettingsService(store, log).currency, AppCurrency.brazilianReal);
  });
}
