import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Language chosen in Profile (task #304).
///
/// `null` = follow the device language (with fallback to Catalan).
class LocaleController extends ChangeNotifier {
  LocaleController({SharedPreferences? preferences})
    : _preferences = preferences;

  /// App instance. Tests inject their own.
  static final LocaleController shared = LocaleController();

  static const preferenceKey = 'app_locale';

  static const supportedLanguageCodes = {'ca', 'es', 'en'};

  SharedPreferences? _preferences;
  Locale? _locale;

  /// Forced language, or null to use the device's one.
  Locale? get locale => _locale;

  /// Reads the saved preference. Without a value or with an unknown code,
  /// it stays in device mode.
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

  /// Saves the language (or removes it to go back to the device's one).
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
      throw StateError('i18n.languageSaveError');
    }
    if (_locale == next) return;
    _locale = next;
    notifyListeners();
  }
}
