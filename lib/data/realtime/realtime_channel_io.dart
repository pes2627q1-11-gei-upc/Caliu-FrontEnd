import 'dart:async';
import 'dart:io';

import 'realtime_channel.dart';

/// Connexió amb el `WebSocket` de `dart:io` (Android, iOS i escriptori).
Future<RealtimeChannel> connectRealtimeChannel(Uri uri) async {
  final socket = await WebSocket.connect(
    uri.toString(),
  ).timeout(const Duration(seconds: 15));
  return _IoRealtimeChannel(socket);
}

class _IoRealtimeChannel implements RealtimeChannel {
  _IoRealtimeChannel(this._socket);

  final WebSocket _socket;

  @override
  late final Stream<String> messages = _socket
      .where((data) => data is String)
      .cast<String>();

  @override
  int? get closeCode => _socket.closeCode;

  @override
  void send(String data) => _socket.add(data);

  @override
  Future<void> close() => _socket.close();
}
