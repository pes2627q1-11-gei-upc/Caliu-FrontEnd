import 'dart:convert';

import 'package:caliu/data/avatar_api.dart';
import 'package:caliu/data/avatar_controller.dart';
import 'package:caliu/data/events_api.dart';
import 'package:caliu/search_screen.dart';
import 'package:caliu/theme/caliu_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/localized_test_app.dart';

void main() {
  testWidgets('el botó de perfil escolta la foto i clear restaura la icona', (
    tester,
  ) async {
    final avatar = AvatarController(MockAvatarApi(latency: Duration.zero));
    addTearDown(avatar.dispose);
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/categories')) {
        return http.Response(jsonEncode({'categories': <String>[]}), 200);
      }
      return http.Response(jsonEncode({'items': [], 'total': 0}), 200);
    });
    addTearDown(client.close);
    var profileOpened = false;
    await tester.pumpWidget(
      LocalizedTestApp(
        home: SearchScreen(
          api: EventsApi(client: client),
          avatar: avatar,
          homeHeader: const SizedBox.shrink(),
          onOpenProfile: () => profileOpened = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final profile = find.byKey(const ValueKey('home-profile-button'));
    final icon = find.descendant(
      of: profile,
      matching: find.byIcon(Icons.person_outline),
    );
    final image = find.descendant(of: profile, matching: find.byType(Image));
    final initialStyle = tester.widget<IconButton>(profile).style!;
    expect(icon, findsOneWidget);
    expect(image, findsNothing);
    expect(tester.getSize(profile), const Size(48, 48));
    expect(find.byTooltip('Obrir el perfil'), findsOneWidget);

    // Simula la foto que es carrega en iniciar sessió.
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
    );
    await avatar.upload(png, contentType: 'image/png');
    await avatar.load();
    await tester.pumpAndSettle();

    expect(icon, findsNothing);
    expect(image, findsOneWidget);
    final photo = tester.widget<Image>(image);
    expect((photo.image as MemoryImage).bytes, png);
    expect(photo.fit, BoxFit.cover);
    expect(
      find.descendant(of: profile, matching: find.byType(ClipOval)),
      findsOneWidget,
    );
    expect(tester.getSize(profile), const Size(48, 48));
    expect(tester.getSize(image), const Size(44, 44));
    expect(
      tester.widget<IconButton>(profile).style!.side!.resolve({}),
      const BorderSide(color: CaliuColors.redSoft, width: 2),
    );
    await tester.tap(profile);
    expect(profileOpened, isTrue);

    avatar.clear();
    await tester.pumpAndSettle();

    expect(icon, findsOneWidget);
    expect(image, findsNothing);
    expect(tester.getSize(profile), const Size(48, 48));
    expect(tester.widget<IconButton>(profile).style, initialStyle);
    expect(tester.takeException(), isNull);
  });
}
