import 'dart:async';

import 'package:caliu/data/locale_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/locale_preferences_stub.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('persisteix i recarrega l’idioma triat', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final first = LocaleController(preferences: prefs);
    await first.load();
    expect(first.locale, isNull);

    await first.setLocale(const Locale('en'));
    expect(first.locale, const Locale('en'));
    expect(prefs.getString(LocaleController.preferenceKey), 'en');

    final second = LocaleController(preferences: prefs);
    await second.load();
    expect(second.locale, const Locale('en'));

    await second.setLocale(null);
    expect(second.locale, isNull);
    expect(prefs.getString(LocaleController.preferenceKey), isNull);

    final third = LocaleController(preferences: prefs);
    await third.load();
    expect(third.locale, isNull);
  });

  test('ignora un codi desat no suportat', () async {
    SharedPreferences.setMockInitialValues({
      LocaleController.preferenceKey: 'fr',
    });
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(preferences: prefs);
    await controller.load();
    expect(controller.locale, isNull);
  });

  test('només notifica quan canvia l’idioma', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(preferences: prefs);
    addTearDown(controller.dispose);
    var notifications = 0;
    controller.addListener(() => notifications++);

    await controller.load();
    await controller.setLocale(null);
    expect(notifications, 0);

    await controller.setLocale(const Locale('en'));
    expect(notifications, 1);

    await controller.load();
    await controller.setLocale(const Locale('en'));
    expect(notifications, 1);

    await controller.setLocale(null);
    await controller.load();
    expect(notifications, 2);
  });

  test('normalitza regions i elimina codis no suportats', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(preferences: prefs);
    addTearDown(controller.dispose);

    await controller.setLocale(const Locale('es', 'MX'));
    expect(controller.locale, const Locale('es'));
    expect(prefs.getString(LocaleController.preferenceKey), 'es');

    await controller.setLocale(const Locale('fr'));
    expect(controller.locale, isNull);
    expect(prefs.getString(LocaleController.preferenceKey), isNull);
    await controller.load();
    expect(controller.locale, isNull);
  });

  test('tria Dispositiu elimina un codi desat desconegut', () async {
    SharedPreferences.setMockInitialValues({
      LocaleController.preferenceKey: 'fr',
    });
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(preferences: prefs);
    addTearDown(controller.dispose);
    await controller.load();
    await controller.setLocale(null);
    expect(prefs.getString(LocaleController.preferenceKey), isNull);
  });

  test('espera el desament abans de canviar i notificar', () async {
    final prefs = LocalePreferencesStub()..pendingWrite = Completer<bool>();
    final controller = LocaleController(preferences: prefs);
    addTearDown(controller.dispose);
    var notifications = 0;
    controller.addListener(() => notifications++);

    final saving = controller.setLocale(const Locale('en'));
    expect(controller.locale, isNull);
    expect(notifications, 0);

    prefs.pendingWrite!.complete(true);
    await saving;
    expect(controller.locale, const Locale('en'));
    expect(notifications, 1);
  });

  for (final throwsError in [false, true]) {
    test(
      'conserva l’idioma si falla desar o eliminar (throw=$throwsError)',
      () async {
        final prefs = LocalePreferencesStub(code: 'en');
        final controller = LocaleController(preferences: prefs);
        addTearDown(controller.dispose);
        await controller.load();
        prefs.failWrites = !throwsError;
        prefs.throwOnWrite = throwsError;
        var notifications = 0;
        controller.addListener(() => notifications++);

        for (final next in [const Locale('ca'), null]) {
          await expectLater(controller.setLocale(next), throwsStateError);
          expect(controller.locale, const Locale('en'));
          expect(prefs.getString(LocaleController.preferenceKey), 'en');
          expect(notifications, 0);
        }
      },
    );
  }

  test('una lectura fallida inicial conserva el mode dispositiu', () async {
    final prefs = LocalePreferencesStub()..failReads = true;
    final controller = LocaleController(preferences: prefs);
    addTearDown(controller.dispose);
    var notifications = 0;
    controller.addListener(() => notifications++);

    await expectLater(controller.load(), throwsStateError);
    expect(controller.locale, isNull);
    expect(notifications, 0);
  });
}
