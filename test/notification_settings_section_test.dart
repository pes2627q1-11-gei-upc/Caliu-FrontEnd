import 'dart:async';
import 'dart:convert';

import 'package:caliu/data/notification_settings_repository.dart';
import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/widgets/notification_settings_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

const _bothEnabled = NotificationSettings(
  nearbyEvents: true,
  chatMessages: true,
);

class _ControlledRepository implements NotificationSettingsRepository {
  final loads = <({String token, Completer<NotificationSettings> result})>[];
  final updates =
      <
        ({
          String token,
          NotificationType type,
          bool enabled,
          Completer<void> result,
        })
      >[];

  @override
  Future<NotificationSettings> fetch(String token) {
    final result = Completer<NotificationSettings>();
    loads.add((token: token, result: result));
    return result.future;
  }

  @override
  Future<void> update(String token, NotificationType type, bool enabled) {
    final result = Completer<void>();
    updates.add((token: token, type: type, enabled: enabled, result: result));
    return result.future;
  }
}

Widget _app(
  NotificationSettingsRepository repository, {
  String token = 'jwt-prova',
  String language = 'ca',
  ValueChanged<String>? onSessionExpired,
}) => LocalizedTestApp(
  locale: Locale(language),
  home: Scaffold(
    body: NotificationSettingsSection(
      token: token,
      repository: repository,
      onSessionExpired: onSessionExpired,
    ),
  ),
);

Finder _toggle(NotificationType type) => find.byKey(ValueKey(type));
SwitchListTile _tile(WidgetTester tester, NotificationType type) =>
    tester.widget<SwitchListTile>(_toggle(type));

Future<void> _loaded(
  WidgetTester tester,
  _ControlledRepository repository, {
  ValueChanged<String>? onSessionExpired,
}) async {
  await tester.pumpWidget(_app(repository, onSessionExpired: onSessionExpired));
  repository.loads.single.result.complete(_bothEnabled);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('espera el GET abans de mostrar els valors del servidor', (
    tester,
  ) async {
    final repository = _ControlledRepository();
    await tester.pumpWidget(_app(repository));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(repository.loads.single.token, 'jwt-prova');

    repository.loads.single.result.complete(
      const NotificationSettings(nearbyEvents: false, chatMessages: true),
    );
    await tester.pumpAndSettle();
    expect(_tile(tester, NotificationType.nearbyEvents).value, isFalse);
    expect(_tile(tester, NotificationType.chatMessages).value, isTrue);
  });

  for (final type in NotificationType.values) {
    testWidgets('${type.name}: canvi immediat abans del PATCH i confirmació', (
      tester,
    ) async {
      final repository = _ControlledRepository();
      await _loaded(tester, repository);

      await tester.tap(_toggle(type));
      await tester.pump();
      expect(_tile(tester, type).value, isFalse);
      expect(_tile(tester, type).onChanged, isNull);
      expect(repository.updates.single.token, 'jwt-prova');
      expect(repository.updates.single.type, type);
      expect(repository.updates.single.enabled, isFalse);

      // A second tap on the same pending switch does not send another PATCH.
      await tester.tap(_toggle(type));
      expect(repository.updates, hasLength(1));
      repository.updates.single.result.complete();
      await tester.pumpAndSettle();
      expect(_tile(tester, type).value, isFalse);
      expect(_tile(tester, type).onChanged, isNotNull);

      await tester.tap(_toggle(type));
      await tester.pump();
      expect(_tile(tester, type).value, isTrue);
      expect(repository.updates.last.enabled, isTrue);
      repository.updates.last.result.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('${type.name}: un PATCH fallit reverteix i permet reintentar', (
      tester,
    ) async {
      final repository = _ControlledRepository();
      await _loaded(tester, repository);
      await tester.tap(_toggle(type));
      await tester.pump();
      expect(_tile(tester, type).value, isFalse);

      repository.updates.single.result.completeError(
        const NotificationSettingsException(statusCode: 503),
      );
      await tester.pumpAndSettle();
      expect(_tile(tester, type).value, isTrue);
      expect(_tile(tester, type).onChanged, isNotNull);
      final l10n = AppLocalizations.of(tester.element(_toggle(type)));
      expect(find.text(l10n.notificationSettingsSaveError), findsOneWidget);

      await tester.tap(_toggle(type));
      repository.updates.last.result.complete();
      await tester.pumpAndSettle();
      expect(_tile(tester, type).value, isFalse);
    });
  }

  testWidgets(
    'dos PATCH simultanis: un revert no desfà el canvi de l’altre tipus',
    (tester) async {
      final repository = _ControlledRepository();
      await _loaded(tester, repository);
      await tester.tap(_toggle(NotificationType.nearbyEvents));
      await tester.pump();
      expect(_tile(tester, NotificationType.chatMessages).onChanged, isNotNull);
      await tester.tap(_toggle(NotificationType.chatMessages));
      await tester.pump();

      repository.updates.last.result.complete();
      await tester.pump();
      repository.updates.first.result.completeError(
        const NotificationSettingsException(),
      );
      await tester.pumpAndSettle();
      expect(_tile(tester, NotificationType.nearbyEvents).value, isTrue);
      expect(_tile(tester, NotificationType.chatMessages).value, isFalse);
    },
  );

  testWidgets('GET fallit: mostra error i reintenta sense enviar PATCH', (
    tester,
  ) async {
    final repository = _ControlledRepository();
    await tester.pumpWidget(_app(repository));
    repository.loads.single.result.completeError(
      const NotificationSettingsException(),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(NotificationSettingsSection)),
    );
    expect(find.text(l10n.notificationSettingsLoadError), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(repository.updates, isEmpty);

    await tester.tap(find.text(l10n.profileRetry));
    repository.loads.last.result.complete(_bothEnabled);
    await tester.pumpAndSettle();
    expect(repository.loads, hasLength(2));
    expect(find.byType(SwitchListTile), findsNWidgets(3));
  });

  testWidgets('401 del GET avisa el perfil i no ofereix canvis ni reintents', (
    tester,
  ) async {
    final repository = _ControlledRepository();
    final expired = <String>[];
    await tester.pumpWidget(_app(repository, onSessionExpired: expired.add));
    repository.loads.single.result.completeError(
      const NotificationSettingsException(statusCode: 401),
    );
    await tester.pumpAndSettle();
    expect(expired, ['jwt-prova']);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(NotificationSettingsSection)),
    );
    expect(find.text(l10n.authSessionInvalid), findsOneWidget);
  });

  testWidgets(
    '401 del PATCH reverteix, bloqueja els dos tipus i avisa el perfil',
    (tester) async {
      final repository = _ControlledRepository();
      final expired = <String>[];
      await _loaded(tester, repository, onSessionExpired: expired.add);
      await tester.tap(_toggle(NotificationType.nearbyEvents));
      repository.updates.single.result.completeError(
        const NotificationSettingsException(statusCode: 401),
      );
      await tester.pumpAndSettle();
      expect(expired, ['jwt-prova']);
      for (final type in NotificationType.values) {
        expect(_tile(tester, type).value, isTrue);
        expect(_tile(tester, type).onChanged, isNull);
      }
      final l10n = AppLocalizations.of(
        tester.element(_toggle(NotificationType.nearbyEvents)),
      );
      expect(find.text(l10n.authSessionInvalid), findsOneWidget);
    },
  );

  testWidgets('un GET antic no substitueix les preferències del nou compte', (
    tester,
  ) async {
    final repository = _ControlledRepository();
    await tester.pumpWidget(_app(repository));
    await tester.pumpWidget(_app(repository, token: 'altre-compte'));
    expect(repository.loads.last.token, 'altre-compte');
    repository.loads.last.result.complete(
      const NotificationSettings(
        nearbyEvents: false,
        chatMessages: false,
        eventReminders: false,
      ),
    );
    await tester.pumpAndSettle();
    repository.loads.first.result.complete(_bothEnabled);
    await tester.pumpAndSettle();
    for (final type in NotificationType.values) {
      expect(_tile(tester, type).value, isFalse);
    }
  });

  testWidgets(
    'un PATCH antic no reverteix ni expira la sessió del nou compte',
    (tester) async {
      final repository = _ControlledRepository();
      final expired = <String>[];
      await _loaded(tester, repository, onSessionExpired: expired.add);
      await tester.tap(_toggle(NotificationType.nearbyEvents));
      await tester.pumpWidget(
        _app(repository, token: 'altre-compte', onSessionExpired: expired.add),
      );
      repository.loads.last.result.complete(
        const NotificationSettings(
          nearbyEvents: false,
          chatMessages: false,
          eventReminders: false,
        ),
      );
      await tester.pumpAndSettle();
      repository.updates.single.result.completeError(
        const NotificationSettingsException(statusCode: 401),
      );
      await tester.pumpAndSettle();
      expect(expired, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
      expect(_tile(tester, NotificationType.nearbyEvents).value, isFalse);
      expect(_tile(tester, NotificationType.nearbyEvents).onChanged, isNotNull);
    },
  );

  testWidgets('les respostes després de tancar la secció no causen errors', (
    tester,
  ) async {
    final repository = _ControlledRepository();
    await tester.pumpWidget(_app(repository));
    await tester.pumpWidget(const SizedBox.shrink());
    repository.loads.single.result.complete(_bothEnabled);
    await tester.pumpAndSettle();

    final secondRepository = _ControlledRepository();
    await _loaded(tester, secondRepository);
    await tester.tap(_toggle(NotificationType.chatMessages));
    await tester.pumpWidget(const SizedBox.shrink());
    secondRepository.updates.single.result.completeError(
      const NotificationSettingsException(),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final (language, title, nearby, chat) in [
    ('ca', 'Notificacions', 'Esdeveniments propers', 'Missatges del xat'),
    ('es', 'Notificaciones', 'Eventos cercanos', 'Mensajes del chat'),
    ('en', 'Notifications', 'Nearby events', 'Chat messages'),
  ]) {
    testWidgets('$language: textos i error traduïts amb un PATCH HTTP fallit', (
      tester,
    ) async {
      final patch = Completer<http.Response>();
      final client = MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            '{"nearbyEvents":true,"chatMessages":true}',
            200,
          );
        }
        expect(request.method, 'PATCH');
        expect(jsonDecode(request.body), {'chatMessages': false});
        return patch.future;
      });
      addTearDown(client.close);
      await tester.pumpWidget(
        _app(
          HttpNotificationSettingsRepository(
            client: client,
            baseUrl: 'http://localhost:3000',
          ),
          language: language,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.text(nearby), findsOneWidget);
      expect(find.text(chat), findsOneWidget);
      await tester.tap(_toggle(NotificationType.chatMessages));
      await tester.pump();
      expect(_tile(tester, NotificationType.chatMessages).value, isFalse);
      patch.complete(http.Response('{}', 503));
      await tester.pumpAndSettle();
      expect(_tile(tester, NotificationType.chatMessages).value, isTrue);
      final l10n = AppLocalizations.of(
        tester.element(_toggle(NotificationType.chatMessages)),
      );
      expect(find.text(l10n.notificationSettingsSaveError), findsOneWidget);
    });
  }
}
