import 'dart:async';
import 'dart:io';

import 'package:carbonado_domain/ai/ai_chat_client.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:test/test.dart';

// ---------------------------------------------------------------------------
// AI chat client test suite
// ---------------------------------------------------------------------------

void main() {
  test('abort closes the connection of a running request', () async {
    const limit = Duration(seconds: 10);
    final received = Completer<void>();
    final closed = Completer<void>();
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    server.listen(
      (socket) => socket.listen(
        (_) {
          if (!received.isCompleted) received.complete();
        },
        onError: (Object _) {},
        onDone: closed.complete,
      ),
    );
    final client = AiChatClient(url: Uri.parse('http://${server.address.host}:${server.port}/'));

    final failure = expectLater(
      client.send(
        provider: AiProvider.scaleway,
        apiKey: 'key',
        model: 'model',
        messages: const [],
        lookups: const [],
        timeout: limit * 2,
      ),
      throwsA(isA<IOException>()),
    );
    await received.future;
    client.abort();

    await closed.future.timeout(limit);
    await failure;
  });
}
