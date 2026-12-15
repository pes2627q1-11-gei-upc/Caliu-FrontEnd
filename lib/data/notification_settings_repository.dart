import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

enum NotificationType { nearbyEvents, chatMessages, eventReminders }

class NotificationSettings {
  const NotificationSettings({
    required this.nearbyEvents,
    required this.chatMessages,
    this.eventReminders = true,
  });

  final bool nearbyEvents;
  final bool chatMessages;
  final bool eventReminders;

  bool enabled(NotificationType type) => switch (type) {
    NotificationType.nearbyEvents => nearbyEvents,
    NotificationType.chatMessages => chatMessages,
    NotificationType.eventReminders => eventReminders,
  };

  NotificationSettings withEnabled(NotificationType type, bool enabled) =>
      NotificationSettings(
        nearbyEvents: type == NotificationType.nearbyEvents
            ? enabled
            : nearbyEvents,
        chatMessages: type == NotificationType.chatMessages
            ? enabled
            : chatMessages,
        eventReminders: type == NotificationType.eventReminders
            ? enabled
            : eventReminders,
      );
}

class NotificationSettingsException implements Exception {
  const NotificationSettingsException({this.statusCode});

  final int? statusCode;
  bool get isUnauthorized => statusCode == 401;
}

/// Account notification preferences (backend #274).
/// The UI does not depend on the transport nor stores these preferences on the
/// device.
abstract interface class NotificationSettingsRepository {
  Future<NotificationSettings> fetch(String token);
  Future<void> update(String token, NotificationType type, bool enabled);
}

/// GET/PATCH /users/me/settings. The PATCH only sends the modified field,
/// keeping the language and the other account preferences.
class HttpNotificationSettingsRepository
    implements NotificationSettingsRepository {
  HttpNotificationSettingsRepository({this._client, String? baseUrl})
    : _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client? _client;
  final String _baseUrl;

  @override
  Future<NotificationSettings> fetch(String token) => _send(token);

  @override
  Future<void> update(String token, NotificationType type, bool enabled) async {
    await _send(token, body: {type.name: enabled});
  }

  Future<NotificationSettings> _send(
    String token, {
    Map<String, bool>? body,
  }) async {
    if (token.isEmpty) {
      throw const NotificationSettingsException(statusCode: 401);
    }
    final client = _client ?? http.Client();
    try {
      final uri = Uri.parse('$_baseUrl/users/me/settings');
      final headers = {
        'authorization': 'Bearer $token',
        if (body != null) 'content-type': 'application/json',
      };
      final response =
          await (body == null
                  ? client.get(uri, headers: headers)
                  : client.patch(uri, headers: headers, body: jsonEncode(body)))
              .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw NotificationSettingsException(statusCode: response.statusCode);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> ||
          decoded['nearbyEvents'] is! bool ||
          decoded['chatMessages'] is! bool ||
          (decoded.containsKey('eventReminders') &&
              decoded['eventReminders'] is! bool)) {
        throw const NotificationSettingsException();
      }
      return NotificationSettings(
        nearbyEvents: decoded['nearbyEvents'] as bool,
        chatMessages: decoded['chatMessages'] as bool,
        eventReminders: decoded['eventReminders'] as bool? ?? true,
      );
    } on NotificationSettingsException {
      rethrow;
    } on Exception {
      throw const NotificationSettingsException();
    } finally {
      if (_client == null) client.close();
    }
  }
}
