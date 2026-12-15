import '../../config.dart';
import 'realtime_channel_io.dart'
    if (dart.library.js_interop) 'realtime_channel_web.dart'
    as platform;

/// Text WebSocket connection, the same on Android and web (task #264).
///
/// It adds no dependency: on mobile it uses `dart:io` and on web the
/// browser `WebSocket`.
abstract interface class RealtimeChannel {
  /// Received text messages. Closed when the connection closes.
  Stream<String> get messages;

  /// Close code (e.g. 4003 if the token has expired), once closed.
  int? get closeCode;

  void send(String data);

  Future<void> close();
}

/// Opens a connection; fails if it cannot connect.
typedef RealtimeConnector = Future<RealtimeChannel> Function(Uri uri);

/// Connector of the current platform.
Future<RealtimeChannel> connectRealtimeChannel(Uri uri) =>
    platform.connectRealtimeChannel(uri);

/// Backend WebSocket URL (`/ws`) from the REST API one:
/// `http` becomes `ws` and `https` becomes `wss`.
Uri realtimeUri([String? baseUrl]) {
  final base = Uri.parse(baseUrl ?? apiBaseUrl);
  final path = base.path.endsWith('/')
      ? base.path.substring(0, base.path.length - 1)
      : base.path;
  return base.replace(
    scheme: base.scheme == 'https' ? 'wss' : 'ws',
    path: '$path/ws',
  );
}
