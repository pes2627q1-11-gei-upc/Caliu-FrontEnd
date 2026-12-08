import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/auth_session.dart';
import 'package:caliu/data/realtime/realtime_channel.dart';

/// Connexió WebSocket simulada: el test hi injecta el que diu el servidor.
class FakeRealtimeChannel implements RealtimeChannel {
  final StreamController<String> _server = StreamController<String>();
  final List<String> sent = [];
  int? _closeCode;
  bool closed = false;

  @override
  Stream<String> get messages => _server.stream;

  @override
  int? get closeCode => _closeCode;

  @override
  void send(String data) => sent.add(data);

  @override
  Future<void> close() async {
    closed = true;
    if (!_server.isClosed) await _server.close();
  }

  /// El servidor envia un JSON.
  void serverSends(Map<String, Object?> json) => _server.add(jsonEncode(json));

  /// El servidor envia un text tal qual (p. ex., un missatge mal format).
  void serverSendsRaw(String data) => _server.add(data);

  /// El servidor tanca la connexió amb [code].
  Future<void> serverCloses([int? code]) async {
    _closeCode = code;
    await _server.close();
  }

  List<Map<String, dynamic>> get sentJson => [
    for (final data in sent) jsonDecode(data) as Map<String, dynamic>,
  ];
}

/// Connector que dona les connexions simulades en ordre i les recorda.
class FakeRealtimeConnector {
  final List<FakeRealtimeChannel> channels = [];
  final List<Uri> uris = [];

  /// Si és cert, la propera connexió falla.
  bool failNext = false;

  Future<RealtimeChannel> call(Uri uri) async {
    uris.add(uri);
    if (failNext) {
      failNext = false;
      throw StateError('Sense connexió');
    }
    final channel = FakeRealtimeChannel();
    channels.add(channel);
    return channel;
  }

  FakeRealtimeChannel get last => channels.last;
}

class FakeRealtimeSession implements AuthSessionStore {
  FakeRealtimeSession([this.token = 'jwt-test']);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}
