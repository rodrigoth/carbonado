import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_domain/ai/ai_chat_client.dart';
import 'package:carbonado_domain/ai/ai_lookups.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/ai_chat_service.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_answer.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_message.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/dto/ai/ai_reply.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_platform/logger/log_service.dart';

final class _RecordingLog implements LogService {
  final List<String> lines = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    lines.add(invocation.positionalArguments.join(' '));
  }
}

final class _Client extends AiChatClient {
  int aborts = 0;
  final List<String> providers = [];
  void Function()? onSend;

  @override
  Future<AiReply> send({
    required AiProvider provider,
    required String? apiKey,
    required String model,
    required List<AiMessage> messages,
    required List<AiLookup> lookups,
    required Duration timeout,
  }) {
    providers.add(provider.name);
    onSend?.call();
    return super.send(
      provider: provider,
      apiKey: apiKey,
      model: model,
      messages: messages,
      lookups: lookups,
      timeout: timeout,
    );
  }

  @override
  void abort() {
    aborts++;
    super.abort();
  }
}

// ---------------------------------------------------------------------------
// AI chat service test suite
// ---------------------------------------------------------------------------

void main() {
  const apiKey = 'scw-secret';
  late HttpServer server;
  late LocalStore store;
  late _RecordingLog log;
  late AiSettingsService settings;
  late AiChatService chat;
  late _Client client;
  late List<Map<String, dynamic>> requests;
  late List<String?> authorizations;
  late List<Object> replies;
  late int status;
  late Duration delay;

  setUp(() async {
    requests = [];
    authorizations = [];
    replies = [];
    status = HttpStatus.ok;
    delay = Duration.zero;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) async {
        requests.add(jsonDecode(await utf8.decodeStream(request)) as Map<String, dynamic>);
        authorizations.add(request.headers.value(HttpHeaders.authorizationHeader));
        await Future<void>.delayed(delay);
        request.response
          ..statusCode = status
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(replies.length == 1 ? replies.single : replies.removeAt(0)));
        await request.response.close();
      });
    log = _RecordingLog();
    store = LocalStore.inMemory();
    AccountService(store, log).create(name: 'Visa', startDate: '2026-01-01', initialBalanceCents: 123456);
    settings = AiSettingsService(store, AiModelService(store, log), log)
      ..addProvider(name: 'Server', url: 'http://${server.address.host}:${server.port}')
      ..setApiKey(apiKey)
      ..setModel('small');
    client = _Client();
    chat = AiChatService(store, settings, log, client: client);
  });

  tearDown(() async {
    await server.close(force: true);
    store.close();
  });

  List<Map<String, dynamic>> messagesOf(int request) =>
      (requests[request]['messages'] as List<dynamic>).cast<Map<String, dynamic>>();

  List<Object?> rolesOf(int request) => [for (final message in messagesOf(request)) message['role']];

  void expectFailure(OpResult<AiAnswer> result, OpErrorCode code, String message) {
    expect(result.code, code);
    expect(result.message, message);
  }

  test('sends the question to the chosen model with the key and the lookups', () async {
    replies = [_text(' Hello ')];

    final result = await chat.ask(' Hi? ');

    expect(result.data!.text, 'Hello');
    expect(authorizations.single, 'Bearer $apiKey');
    expect(requests.single['model'], 'small');
    expect(requests.single['tools'], hasLength(AiLookup.values.length));
    expect(messagesOf(0).last, {'role': 'user', 'content': 'Hi?'});
    expect(jsonEncode(requests.single), isNot(contains(apiKey)));
  });

  test('runs a lookup, sends its result and adds the tokens', () async {
    replies = [_call('accounts'), _text('1234.56')];

    final answer = (await chat.ask('Balance?')).data!;

    expect(answer.text, '1234.56');
    expect(answer.usage.inputTokens, 20);
    expect(answer.usage.cachedInputTokens, 8);
    expect(answer.usage.outputTokens, 4);
    expect(rolesOf(1), ['system', 'user', 'assistant', 'tool']);
    expect(messagesOf(1).last['tool_call_id'], 'call-1');
    expect(messagesOf(1).last['content'], contains('1234.56'));
  });

  test('runs every lookup of one reply and links each result to its request', () async {
    replies = [
      _calls([
        _toolCall('march', 'month_summary', '{"month": "2026-03"}'),
        _toolCall('april', 'month_summary', '{"month": "2026-04"}'),
      ]),
      _text('Answer'),
    ];

    expect((await chat.ask('March and April?')).data!.text, 'Answer');

    expect(rolesOf(1), ['system', 'user', 'assistant', 'tool', 'tool']);
    final results = messagesOf(1).skip(3).toList();
    expect([for (final result in results) result['tool_call_id']], ['march', 'april']);
    expect(
      [for (final result in results) (jsonDecode(result['content'] as String) as Map<String, dynamic>)['month']],
      ['2026-03', '2026-04'],
    );
  });

  test('reports an unreadable tool call and forgets the question', () async {
    replies = [
      _calls([
        {'id': 'call-1', 'type': 'function'},
      ]),
    ];
    expectFailure(await chat.ask('Broken?'), OpErrorCode.serviceFailure, AiStrings.chatFailed);

    replies = [_text('Answer')];
    await chat.ask('Again?');
    expect(rolesOf(1), ['system', 'user']);
  });

  test('keeps the conversation until it is cleared', () async {
    replies = [_text('Answer')];

    await chat.ask('First?');
    await chat.ask('Second?');
    chat.clear();
    await chat.ask('Third?');

    expect(rolesOf(1), ['system', 'user', 'assistant', 'user']);
    expect(rolesOf(2), ['system', 'user']);
  });

  test('keeps the question and the answer, but not the lookups', () async {
    replies = [_call('accounts'), _text('1234.56'), _text('Answer')];

    await chat.ask('Balance?');
    await chat.ask('Next?');

    expect(rolesOf(2), ['system', 'user', 'assistant', 'user']);
    expect([for (final message in messagesOf(2).skip(1)) message['content']], ['Balance?', '1234.56', 'Next?']);
  });

  test('keeps the earlier conversation when a question fails', () async {
    replies = [_text('First answer')];
    await chat.ask('First?');

    status = HttpStatus.internalServerError;
    expectFailure(await chat.ask('Failed?'), OpErrorCode.serviceFailure, AiStrings.chatFailed);

    status = HttpStatus.ok;
    await chat.ask('Next?');
    expect(
      [for (final message in messagesOf(2).skip(1)) message['content']],
      ['First?', 'First answer', 'Next?'],
    );
  });

  test('stops after the maximum number of rounds and forgets the question', () async {
    settings.setLimit('rounds', '3');
    replies = [_call('accounts')];

    expectFailure(await chat.ask('Loop?'), OpErrorCode.serviceFailure, AiStrings.tooManyLookups);
    expect(requests, hasLength(4));

    replies = [_text('Answer')];
    await chat.ask('Again?');
    expect(messagesOf(requests.length - 1), hasLength(2));
  });

  test('stops when one question asks for too many lookups', () async {
    settings.setLimit('lookups', '3');
    final twoCalls = _calls([_toolCall('first', 'accounts', '{}'), _toolCall('second', 'accounts', '{}')]);
    replies = [twoCalls, _call('accounts'), _text('Three')];

    expect((await chat.ask('Three?')).data!.text, 'Three');

    replies = [twoCalls, twoCalls, _text('Four')];
    expectFailure(await chat.ask('Four?'), OpErrorCode.serviceFailure, AiStrings.tooManyLookups);
    expect(requests, hasLength(5));
  });

  test('stops when all the rounds together take too long', () async {
    store.setMeta(AiLimit.seconds.key, '1');
    delay = const Duration(milliseconds: 200);
    replies = [_call('accounts')];

    expectFailure(await chat.ask('Slow?'), OpErrorCode.serviceFailure, AiStrings.chatTimeout);
    expect(requests.length, greaterThan(1));
  });

  test('cancel stops the question at once and keeps the earlier conversation', () async {
    replies = [_text('First answer')];
    await chat.ask('First?');

    delay = const Duration(seconds: 5);
    final cancelled = chat.ask('Cancelled?');
    while (requests.length < 2) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    chat.cancel();
    expectFailure(
      await cancelled.timeout(const Duration(seconds: 2)),
      OpErrorCode.cancelled,
      AiStrings.chatCancelled,
    );
    expect(client.aborts, 1);

    delay = Duration.zero;
    expect((await chat.ask('Next?')).ok, isTrue);
    expect(
      [for (final message in messagesOf(2).skip(1)) message['content']],
      ['First?', 'First answer', 'Next?'],
    );
  });

  test('cancel without a question does nothing', () async {
    replies = [_text('Answer')];
    chat.cancel();

    expect((await chat.ask('Hi?')).ok, isTrue);
  });

  test('allows the default number of rounds', () async {
    replies = [for (var round = 0; round < AiLimit.rounds.defaultValue; round++) _call('accounts'), _text('Answer')];

    expect((await chat.ask('Hi?')).ok, isTrue);
  });

  test('refuses an empty question, a missing model and a missing provider without a request', () async {
    expectFailure(await chat.ask(' '), OpErrorCode.invalidValue, AiStrings.questionRequired);

    settings.addProvider(name: 'Other', url: 'http://${server.address.host}:${server.port}/other');
    expectFailure(await chat.ask('Hi?'), OpErrorCode.notFound, AiStrings.modelMissing);

    settings
      ..removeProvider('Other')
      ..removeProvider('Server');
    expectFailure(await chat.ask('Hi?'), OpErrorCode.notFound, AiStrings.providerMissing);

    expect(requests, isEmpty);
  });

  test('asks a server without a key', () async {
    settings.removeApiKey();
    replies = [_text('Answer')];

    expect((await chat.ask('Hi?')).ok, isTrue);
    expect(authorizations, [null]);

    status = HttpStatus.unauthorized;
    expectFailure(await chat.ask('Hi?'), OpErrorCode.serviceFailure, AiStrings.apiKeyMissing('Server'));
  });

  test('reports a model that cannot use the lookups and logs the reason of the server', () async {
    status = HttpStatus.badRequest;
    replies = [
      {
        'error': {'message': 'small does not support tools'},
      },
    ];

    expectFailure(await chat.ask('Hi?'), OpErrorCode.serviceFailure, AiStrings.modelWithoutLookups('small'));
    expect(log.lines.last, contains('small does not support tools'));
  });

  test('does not blame the lookups for a model name with "tool" or a busy server', () async {
    settings.setModel('my-tool-model');
    status = HttpStatus.notFound;
    replies = [
      {'error': 'model "my-tool-model" not found'},
    ];
    expectFailure(await chat.ask('Hi?'), OpErrorCode.serviceFailure, AiStrings.chatFailed);

    status = HttpStatus.tooManyRequests;
    replies = [
      {'error': 'Rate limit on tool calls'},
    ];
    expectFailure(await chat.ask('Hi?'), OpErrorCode.serviceFailure, AiStrings.chatFailed);
  });

  test('hides the key and the question that the server repeats in its error', () async {
    status = HttpStatus.badRequest;
    replies = [
      [
        {
          'error': {'message': 'Bad input "private question" for $apiKey'},
        },
      ],
    ];

    await chat.ask('private question');
    expect(log.lines.last, contains('Bad input "***" for ***'));

    status = HttpStatus.forbidden;
    replies = [
      {'message': 'Model not in your plan, $apiKey'},
    ];
    await chat.ask('Hi?');
    expect(log.lines.last, contains('403: Model not in your plan, ***'));
  });

  test('reports another refusal of the server as a failed answer and logs its reason', () async {
    status = HttpStatus.notFound;
    replies = [
      {'error': 'model not found'},
    ];

    expectFailure(await chat.ask('Hi?'), OpErrorCode.serviceFailure, AiStrings.chatFailed);
    expect(log.lines.last, contains('model not found'));
  });

  test('sends back the reasoning and the extra content of a reply', () async {
    const extraContent = {
      'google': {'thought_signature': 'signature'},
    };
    replies = [
      _reply({
        'role': 'assistant',
        'content': null,
        'reasoning_content': 'Look first',
        'tool_calls': [
          {..._toolCall('call-1', 'accounts', '{}'), 'extra_content': extraContent},
        ],
      }),
      _reply({'role': 'assistant', 'content': 'Answer', 'reasoning_content': 'Then answer'}),
      _text('Next'),
    ];

    expect((await chat.ask('Balance?')).data!.text, 'Answer');
    await chat.ask('Next?');

    final lookup = messagesOf(1)[2];
    expect(lookup['reasoning_content'], 'Look first');
    expect(((lookup['tool_calls'] as List<dynamic>).single as Map<String, dynamic>)['extra_content'], extraContent);
    expect(messagesOf(2)[2]['reasoning_content'], 'Then answer');
  });

  test('starts a new conversation when the URL of the provider changes', () async {
    replies = [_text('Answer')];
    await chat.ask('First?');

    settings
      ..updateProvider('Server', url: 'http://${server.address.host}:${server.port}/new')
      ..setModel('small');
    await chat.ask('Second?');

    expect(rolesOf(1), ['system', 'user']);
    expect(authorizations.last, isNull);
  });

  test('reports a refused key, a server error and an unreadable reply', () async {
    replies = [_text('ignored')];
    status = HttpStatus.unauthorized;
    expectFailure(await chat.ask('Hi?'), OpErrorCode.serviceFailure, AiStrings.apiKeyRefused('Server'));

    status = HttpStatus.internalServerError;
    expectFailure(await chat.ask('Hi?'), OpErrorCode.serviceFailure, AiStrings.chatFailed);

    status = HttpStatus.ok;
    replies = [const <String, Object>{}];
    expectFailure(await chat.ask('Hi?'), OpErrorCode.serviceFailure, AiStrings.chatFailed);
  });

  void useOther() {
    settings
      ..addProvider(name: 'Other', url: 'http://${server.address.host}:${server.port}')
      ..setApiKey('other-secret')
      ..setModel('medium');
  }

  test('starts a new conversation with the key and the model of the new provider', () async {
    replies = [_text('Answer')];
    await chat.ask('First?');
    useOther();

    expect((await chat.ask('Second?')).ok, isTrue);

    expect(client.providers, ['Server', 'Other']);
    expect(rolesOf(1), ['system', 'user']);
    expect(messagesOf(1).last['content'], 'Second?');
    expect(requests[1]['model'], 'medium');
    expect(authorizations, ['Bearer $apiKey', 'Bearer other-secret']);
  });

  test('finishes a question with its provider when the provider changes', () async {
    replies = [_call('accounts'), _text('Answer'), _text('Other')];
    client.onSend = () {
      client.onSend = null;
      useOther();
    };

    expect((await chat.ask('First?')).ok, isTrue);
    expect(client.providers, ['Server', 'Server']);
    expect(authorizations, ['Bearer $apiKey', 'Bearer $apiKey']);

    await chat.ask('Second?');
    expect(client.providers.last, 'Other');
    expect(rolesOf(2), ['system', 'user']);
  });

  test('keeps a late answer out of the conversation of the new provider', () async {
    replies = [_text('Answer')];
    late Future<OpResult<AiAnswer>> second;
    client.onSend = () {
      client.onSend = null;
      useOther();
      second = chat.ask('Second?');
    };

    expect((await chat.ask('First?')).ok, isTrue);
    expect((await second).ok, isTrue);
    await chat.ask('Third?');

    expect([for (final message in messagesOf(2)) message['content']].skip(1), ['Second?', 'Answer', 'Third?']);
  });

  test('reads the text of an answer sent in parts, without the reasoning', () async {
    replies = [
      _reply({
        'role': 'assistant',
        'content': [
          {
            'type': 'thinking',
            'thinking': [
              {'type': 'text', 'text': 'Hidden reasoning'},
            ],
          },
          {'type': 'text', 'text': 'You spent '},
          {'type': 'text', 'text': '45.30 euros.'},
        ],
      }),
    ];

    expect((await chat.ask('Hi?')).data!.text, 'You spent 45.30 euros.');
  });

  test('logs no question, answer, amount or key', () async {
    replies = [_call('accounts'), _text('private answer')];
    await chat.ask('private question');
    settings.setApiKey('$apiKey\nbroken');
    expectFailure(await chat.ask('private question'), OpErrorCode.serviceFailure, AiStrings.chatFailed);

    final logged = log.lines.join('\n');
    expect(logged, contains('AI lookup accounts'));
    for (final hidden in ['private', '1234.56', apiKey]) {
      expect(logged, isNot(contains(hidden)));
    }
  });
}

// ---------------------------------------------------------------------------
// Replies of the model
// ---------------------------------------------------------------------------

Map<String, Object> _text(String content) => _reply({'role': 'assistant', 'content': content});

Map<String, Object> _call(String name) => _calls([_toolCall('call-1', name, '{}')]);

Map<String, Object> _calls(List<Map<String, Object>> toolCalls) =>
    _reply({'role': 'assistant', 'content': null, 'tool_calls': toolCalls});

Map<String, Object> _toolCall(String id, String name, String arguments) => {
  'id': id,
  'type': 'function',
  'function': {'name': name, 'arguments': arguments},
};

Map<String, Object> _reply(Map<String, Object?> message) => {
  'choices': [
    {'message': message},
  ],
  'usage': {
    'prompt_tokens': 10,
    'completion_tokens': 2,
    'prompt_tokens_details': {'cached_tokens': 4},
  },
};
