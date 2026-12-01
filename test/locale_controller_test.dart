import 'package:caliu/data/locale_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
}
