import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Idioma triat a Perfil (tasca #304).
///
/// `null` = seguir l'idioma del dispositiu (amb fallback a català).
class LocaleController extends ChangeNotifier {
  LocaleController({SharedPreferences? preferences})
    : _preferences = preferences;

  /// Instància de l'app. Els tests n'injecten una de pròpia.
  static final LocaleController shared = LocaleController();

  static const preferenceKey = 'app_locale';

  static const supportedLanguageCodes = {'ca', 'es', 'en'};

  SharedPreferences? _preferences;
  Locale? _locale;

  /// Idioma forçat, o null per usar el del dispositiu.
  Locale? get locale => _locale;

  /// Llegeix la preferència desada. Sense valor o amb un codi desconegut,
  /// queda en mode dispositiu.
  Future<void> load() async {
    final prefs = _preferences ??= await SharedPreferences.getInstance();
    final code = prefs.getString(preferenceKey);
    final next = code != null && supportedLanguageCodes.contains(code)
        ? Locale(code)
        : null;
    if (_locale == next) return;
    _locale = next;
    notifyListeners();
  }

  /// Desa l'idioma (o el treu per tornar al del dispositiu).
  Future<void> setLocale(Locale? locale) async {
    final code = locale?.languageCode;
    final next = code != null && supportedLanguageCodes.contains(code)
        ? Locale(code)
        : null;
    final prefs = _preferences ??= await SharedPreferences.getInstance();
    final saved = next == null
        ? await prefs.remove(preferenceKey)
        : await prefs.setString(preferenceKey, next.languageCode);
    if (!saved) {
      throw StateError('No s’ha pogut desar l’idioma.');
    }
    if (_locale == next) return;
    _locale = next;
    notifyListeners();
  }
}
