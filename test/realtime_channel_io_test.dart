import 'dart:async';
import 'dart:io';

import 'package:caliu/data/realtime/realtime_channel.dart';
import 'package:flutter_test/flutter_test.dart';

/// Local WebSocket server: answers `pong` to `ping`, closes with 4003 when
/// it receives `tanca` and, on connecting, sends a binary message (must be
/// ignored).
class _LocalServer {
  late final HttpServer _server;
  final List<WebSocket> sockets = [];

  int get port => _server.port;

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) async {
      final socket = await WebSocketTransformer.upgrade(request);
      sockets.add(socket);
      socket.add(<int>[1, 2, 3]);
      socket.listen((data) {
        if (data == 'ping') socket.add('pong');
        if (data == 'tanca') socket.close(4003, 'Token caducat');
      });
    });
  }

  Future<void> stop() async {
    for (final socket in sockets) {
      await socket.close();
    }
    await _server.close(force: true);
  }
}

void main() {
  late _LocalServer server;

  setUp(() async {
    server = _LocalServer();
    await server.start();
  });

  tearDown(() => server.stop());

  test(
    'envia i rep text, ignora el binari i dona el codi de tancament',
    () async {
      final channel = await connectRealtimeChannel(
        Uri.parse('ws://127.0.0.1:${server.port}/ws'),
      );
      final received = <String>[];
      final pong = Completer<void>();
      final done = Completer<void>();
      channel.messages.listen((data) {
        received.add(data);
        if (data == 'pong' && !pong.isCompleted) pong.complete();
      }, onDone: done.complete);

      channel.send('ping');
      await pong.future.timeout(const Duration(seconds: 5));
      expect(received, ['pong']);

      channel.send('tanca');
      await done.future.timeout(const Duration(seconds: 5));
      expect(channel.closeCode, 4003);
    },
  );

  test('close tanca la connexió', () async {
    final channel = await connectRealtimeChannel(
      Uri.parse('ws://127.0.0.1:${server.port}/ws'),
    );
    final done = Completer<void>();
    channel.messages.listen((_) {}, onDone: done.complete);

    await channel.close();
    await done.future.timeout(const Duration(seconds: 5));
    expect(channel.closeCode, isNotNull);
  });

  test('falla si no hi ha cap servidor escoltant', () async {
    final free = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = free.port;
    await free.close();

    await expectLater(
      connectRealtimeChannel(Uri.parse('ws://127.0.0.1:$port/ws')),
      throwsA(anything),
    );
  });
}
