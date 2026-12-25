import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_cli/app/ai/ai_group.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/console/command_line_parser.dart';
import 'package:carbonado_cli/console/command_line_tokenizer.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/ai/ai_catalog.dart';
import 'package:carbonado_domain/ai/ai_chat_client.dart';
import 'package:carbonado_domain/ai/ai_lookups.dart';
import 'package:carbonado_domain/api/ai_chat_service.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_gates.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_path.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_message.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/dto/ai/ai_preset.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/dto/ai/ai_reply.dart';
import 'package:carbonado_domain/dto/ai/ai_usage.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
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

final class _Progress implements CommandProgress {
  @override
  void report(CommandProgressStep step) {}
}

final class _Unused implements CommandFiles {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

final class _Console implements ShellConsole {
  String? secret;

  @override
  Future<String?> readSecret(String prompt) async => secret;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

final class _Login implements LoginService {
  @override
  bool isAgent = false;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

class _FakeClient extends AiChatClient {
  final List<int> messageCounts = [];

  @override
  Future<AiReply> send({
    required AiProvider provider,
    required String? apiKey,
    required String model,
    required List<AiMessage> messages,
    required List<AiLookup> lookups,
    required Duration timeout,
  }) async {
    messageCounts.add(messages.length);
    return const AiReply(
      message: AiMessage(role: AiRole.assistant, content: 'Bonjour'),
      usage: AiUsage(inputTokens: 30, cachedInputTokens: 10, outputTokens: 5),
    );
  }
}

class _FakeCatalog extends AiCatalog {
  bool offline = false;

  @override
  Future<List<String>> download(AiProvider provider, String? apiKey) async {
    if (offline) throw const SocketException('offline');
    return const ['downloaded'];
  }
}

// ---------------------------------------------------------------------------
// AI group test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late _FakeCatalog catalog;
  late AiModelService models;
  late AiSettingsService settings;
  late _FakeClient client;
  late _Login login;
  late _Console console;
  late CommandRunner runner;

  setUp(() {
    store = LocalStore.inMemory();
    catalog = _FakeCatalog();
    models = AiModelService(store, log, catalog: catalog);
    settings = AiSettingsService(store, models, log)
      ..addProvider(name: 'Mistral', url: AiPreset.mistral.url)
      ..addProvider(name: 'Scaleway', url: AiPreset.scaleway.url);
    login = _Login();
    console = _Console();
    client = _FakeClient();
    runner = CommandRunner(
      registry: CommandRegistry.build(
        core: [
          buildAiGroup(
            models: models,
            settings: settings,
            chat: AiChatService(store, settings, log, client: client),
            login: login,
            console: console,
          ),
        ],
      ),
      access: _Access(),
      context: CommandContext(progress: _Progress(), files: _Unused()),
      log: log,
    );
  });

  tearDown(() => store.close());

  Future<CommandRunResult> run(String line) {
    final command = parseCommandLine(tokenizeCommandLine(line).data!).data!;
    return runner.run(CommandPath.root.resolve(command.target), command.arguments, _Yes());
  }

  List<List<String>> rowsOf(CommandRunResult result) => [
    for (final row in (result.output! as TableOutput).rows) row.cells,
  ];

  String textOf(CommandRunResult result) => (result.output! as MessageOutput).text;

  test('models shows the list of the chosen provider and its date', () async {
    final downloadedMs = DateTime(2026, 12, 21, 10).millisecondsSinceEpoch;
    models.save(settings.provider!, AiModelList(downloadedMs: downloadedMs, models: const ['large', 'small']));

    final result = await run('/ai/models');

    expect(rowsOf(result), [
      ['large'],
      ['small'],
    ]);
    expect((result.output! as TableOutput).note, CliStrings.aiModelsNote('2026-12-21'));
  });

  test('providers shows the URLs, the chosen provider and the privacy message', () async {
    settings.setProvider('Mistral');

    final result = await run('/ai/providers');

    expect(rowsOf(result), [
      ['Mistral', AiPreset.mistral.url, CliStrings.aiProviderChosen],
      ['Scaleway', AiPreset.scaleway.url, ''],
    ]);
    expect((result.output! as TableOutput).note, AiStrings.privacy(settings.provider!));
  });

  test('provider changes the provider and shows the privacy message', () async {
    final text = textOf(await run('/ai/provider Mistral'));

    expect(settings.provider!.name, 'Mistral');
    expect(text, contains(CliStrings.aiProviderSet('Mistral')));
    expect(text, contains(AiStrings.privacy(settings.provider!)));
  });

  test('provider refuses an unknown name', () async {
    expect((await run('/ai/provider other')).status, isNot(CommandRunStatus.ok));
    expect(settings.provider!.name, 'Scaleway');
  });

  test('presets shows the known providers', () async {
    expect(rowsOf(await run('/ai/presets')), [
      for (final preset in AiPreset.values) [preset.label, preset.url],
    ]);
  });

  test('add-provider adds a provider, chooses it and shows the privacy message', () async {
    final text = textOf(await run('/ai/add-provider "My server" http://192.168.1.20:11434/v1'));

    expect(settings.provider!.name, 'My server');
    expect(text, contains(AiStrings.privacy(settings.provider!)));
  });

  test('add-provider refuses an invalid URL', () async {
    expect((await run('/ai/add-provider Other example.com')).message, AiStrings.providerUrlInvalid);
    expect(settings.provider!.name, 'Scaleway');
  });

  test('edit-provider changes only the given values', () async {
    expect(
      textOf(await run('/ai/edit-provider Scaleway --name Cloud')),
      contains(CliStrings.aiProviderUpdated('Cloud')),
    );
    expect(settings.provider!.url, AiPreset.scaleway.url);

    final text = textOf(await run('/ai/edit-provider Cloud --url http://api.example.com/v1'));
    expect(settings.provider!.name, 'Cloud');
    expect(settings.provider!.url, 'http://api.example.com/v1');
    expect(text, contains(AiStrings.privacy(settings.provider!)));
  });

  test('remove-provider names the provider that replaces the chosen one', () async {
    final text = textOf(await run('/ai/remove-provider Scaleway'));

    expect(text, contains(CliStrings.aiProviderRemoved('Scaleway')));
    expect(text, contains(CliStrings.aiProviderSet('Mistral')));
    expect(text, contains(AiStrings.privacy(settings.provider!)));
  });

  test('remove-provider of another provider keeps the chosen one', () async {
    expect(textOf(await run('/ai/remove-provider Mistral')), CliStrings.aiProviderRemoved('Mistral'));
    expect(settings.provider!.name, 'Scaleway');
  });

  test('without a provider, the commands fail with a message', () async {
    await run('/ai/remove-provider Scaleway');
    await run('/ai/remove-provider Mistral');
    expect(settings.providers, isEmpty);

    for (final line in ['/ai/models', '/ai/refresh', '/ai/key', '/ai/remove-key', '/ai/use small', '/ai/ask "Hi?"']) {
      expect((await run(line)).message, AiStrings.providerMissing, reason: line);
    }
    expect(((await run('/ai/providers')).output! as TableOutput).note, CliStrings.aiNoProviders);
    expect((await run('/ai/status')).status, CommandRunStatus.ok);
  });

  test('key is saved for the chosen provider only', () async {
    console.secret = 'secret';
    await run('/ai/provider Mistral');

    final result = await run('/ai/key');

    expect((result.output! as MessageOutput).text, CliStrings.aiKeySaved('Mistral'));
    expect(settings.apiKey, 'secret');
    settings.setProvider('scaleway');
    expect(settings.apiKey, isNull);
  });

  test('refresh shows the downloaded models', () async {
    models.save(settings.provider!, const AiModelList(downloadedMs: 0, models: []));

    expect(rowsOf(await run('/ai/refresh')).single.first, 'downloaded');
  });

  test('refresh without network fails with a message', () async {
    catalog.offline = true;

    final result = await run('/ai/refresh');

    expect(result.status, isNot(CommandRunStatus.ok));
    expect(result.message, AiStrings.modelsDownloadFailed);
  });

  test('key saves the typed key, and remove-key removes it', () async {
    console.secret = 'secret';

    expect((await run('/ai/key')).status, CommandRunStatus.ok);
    expect(settings.apiKey, 'secret');

    expect((await run('/ai/remove-key')).status, CommandRunStatus.ok);
    expect(settings.apiKey, isNull);
  });

  test('an agent session cannot change or remove the key', () async {
    settings.setApiKey('secret');
    login.isAgent = true;
    console.secret = 'other';

    for (final line in ['/ai/key', '/ai/remove-key']) {
      final result = await run(line);

      expect(result.status, isNot(CommandRunStatus.ok));
      expect(result.message, CliStrings.aiKeyAgentRefused);
    }
    expect(settings.apiKey, 'secret');
  });

  test('an agent session cannot change the provider, the model or the limits', () async {
    login.isAgent = true;

    for (final line in [
      '/ai/provider Mistral',
      '/ai/add-provider Other https://api.example.com',
      '/ai/edit-provider Scaleway --url https://api.example.com',
      '/ai/remove-provider Mistral',
      '/ai/use downloaded',
      '/ai/limit rounds 5',
    ]) {
      expect((await run(line)).message, CliStrings.aiSettingsAgentRefused);
    }
    expect(settings.providers, hasLength(2));
    expect(settings.provider!.url, AiPreset.scaleway.url);
    expect(settings.modelId, isNull);
    expect(settings.limit(AiLimit.rounds), AiLimit.rounds.defaultValue);
  });

  group('chat', () {
    setUp(() {
      settings
        ..setApiKey('secret')
        ..setModel('downloaded');
    });

    test('ask shows the answer and the tokens', () async {
      final fields = ((await run('/ai/ask "Combien ?"')).output! as FieldsOutput).fields;

      expect([for (final field in fields) field.value], ['Bonjour', CliStrings.aiTokens(30, 10, 5)]);
    });

    test('ask continues the conversation until new', () async {
      await run('/ai/ask "Un ?"');
      await run('/ai/ask "Deux ?"');
      await run('/ai/new');
      await run('/ai/ask "Trois ?"');

      expect(client.messageCounts, [2, 4, 2]);
    });

    test('an agent session cannot ask', () async {
      login.isAgent = true;

      final result = await run('/ai/ask "Combien ?"');

      expect(result.message, CliStrings.aiAskAgentRefused);
      expect(client.messageCounts, isEmpty);
    });
  });

  test('ask without a model fails with a message', () async {
    expect((await run('/ai/ask "Combien ?"')).message, AiStrings.modelMissing);
  });

  test('key without input fails', () async {
    final result = await run('/ai/key');

    expect(result.status, isNot(CommandRunStatus.ok));
    expect(result.message, AiStrings.apiKeyRequired('Scaleway'));
  });

  test('status shows the chosen model and never the key', () async {
    List<String> valuesOf(CommandRunResult result) => [
      for (final field in (result.output! as FieldsOutput).fields) field.value,
    ];
    final provider = ['Scaleway', AiPreset.scaleway.url];
    expect(valuesOf(await run('/ai/status')), [
      ...provider,
      CliStrings.aiNotSet,
      CliStrings.aiNotSet,
      '100',
      '20',
      '8',
      '120',
    ]);

    settings.setApiKey('secret');
    expect((await run('/ai/use downloaded')).status, CommandRunStatus.ok);
    expect((await run('/ai/limit lookups 30')).status, CommandRunStatus.ok);

    expect(valuesOf(await run('/ai/status')), [
      ...provider,
      CliStrings.aiKeySet,
      'downloaded',
      '100',
      '30',
      '8',
      '120',
    ]);
  });

  test('limit refuses a number out of the range', () async {
    final result = await run('/ai/limit rounds 50');

    expect(result.status, isNot(CommandRunStatus.ok));
    expect(result.message, AiStrings.limitRange('50', 1, 20));
  });

  test('use saves a typed model, with a warning when it is not in the list', () async {
    models.save(settings.provider!, const AiModelList(downloadedMs: 0, models: ['small']));

    expect(textOf(await run('/ai/use small')), CliStrings.aiModelSet('small'));
    expect(textOf(await run('/ai/use other')), contains(AiStrings.modelNotInList('other')));
    expect(settings.modelId, 'other');
  });
}
