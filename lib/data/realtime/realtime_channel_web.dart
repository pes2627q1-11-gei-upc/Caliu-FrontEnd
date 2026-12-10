import 'dart:async';
import 'dart:js_interop';

import 'realtime_channel.dart';

@JS('WebSocket')
extension type _JsWebSocket._(JSObject _) implements JSObject {
  external factory _JsWebSocket(String url);

  external void send(String data);

  external void close();

  external set onopen(JSFunction? value);

  external set onmessage(JSFunction? value);

  external set onerror(JSFunction? value);

  external set onclose(JSFunction? value);
}

extension type _JsMessageEvent._(JSObject _) implements JSObject {
  external JSAny? get data;
}

extension type _JsCloseEvent._(JSObject _) implements JSObject {
  external int get code;
}

/// Connexió amb el `WebSocket` del navegador (Flutter Web).
Future<RealtimeChannel> connectRealtimeChannel(Uri uri) {
  final opened = Completer<RealtimeChannel>();
  final socket = _JsWebSocket(uri.toString());
  final channel = _WebRealtimeChannel(socket);
  socket.onopen = ((JSAny? _) {
    if (!opened.isCompleted) opened.complete(channel);
  }).toJS;
  socket.onmessage = ((_JsMessageEvent event) {
    final data = event.data.dartify();
    if (data is String) channel._messages.add(data);
  }).toJS;
  socket.onerror = ((JSAny? _) {
    if (!opened.isCompleted) {
      opened.completeError(StateError('No s’ha pogut obrir el WebSocket'));
    }
  }).toJS;
  socket.onclose = ((_JsCloseEvent event) {
    channel._closeCode = event.code;
    if (!opened.isCompleted) {
      opened.completeError(StateError('WebSocket tancat (${event.code})'));
    }
    channel._messages.close();
  }).toJS;
  return opened.future.timeout(
    const Duration(seconds: 15),
    onTimeout: () {
      socket.close();
      throw TimeoutException('WebSocket');
    },
  );
}

class _WebRealtimeChannel implements RealtimeChannel {
  _WebRealtimeChannel(this._socket);

  final _JsWebSocket _socket;
  final StreamController<String> _messages = StreamController<String>();
  int? _closeCode;

  @override
  Stream<String> get messages => _messages.stream;

  @override
  int? get closeCode => _closeCode;

  @override
  void send(String data) => _socket.send(data);

  @override
  Future<void> close() async => _socket.close();
}
