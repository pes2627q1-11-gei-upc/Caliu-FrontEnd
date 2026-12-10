import '../../config.dart';
import 'realtime_channel_io.dart'
    if (dart.library.js_interop) 'realtime_channel_web.dart'
    as platform;

/// Connexió WebSocket de text, igual a Android i a web (tasca #264).
///
/// No afegeix cap dependència: a mòbil fa servir `dart:io` i a web el
/// `WebSocket` del navegador.
abstract interface class RealtimeChannel {
  /// Missatges de text rebuts. Es tanca quan es tanca la connexió.
  Stream<String> get messages;

  /// Codi de tancament (p. ex. 4003 si el token ha caducat), un cop tancada.
  int? get closeCode;

  void send(String data);

  Future<void> close();
}

/// Obre una connexió; falla si no s'hi pot connectar.
typedef RealtimeConnector = Future<RealtimeChannel> Function(Uri uri);

/// Connector de la plataforma actual.
Future<RealtimeChannel> connectRealtimeChannel(Uri uri) =>
    platform.connectRealtimeChannel(uri);

/// URL del WebSocket del backend (`/ws`) a partir de la de l'API REST:
/// `http` passa a `ws` i `https` a `wss`.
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
