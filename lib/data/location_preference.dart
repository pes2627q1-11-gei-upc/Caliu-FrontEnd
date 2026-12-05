import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferència local «usar la meva ubicació» (tasca #301).
///
/// L'app no pot revocar el permís del sistema: aquesta preferència només fa
/// que Caliu deixi de llegir la ubicació del dispositiu.
class LocationPreference extends ChangeNotifier {
  LocationPreference({SharedPreferences? preferences}) : _prefs = preferences;

  /// Instància de l'app. Els tests n'injecten una de pròpia.
  static final LocationPreference shared = LocationPreference();

  static const preferenceKey = 'use_location';

  SharedPreferences? _prefs;
  bool _enabled = true;
  bool _loaded = false;

  /// `true` per defecte: es pot llegir la ubicació del dispositiu.
  bool get enabled => _enabled;

  /// Llegeix el valor desat. Si no es pot llegir, es manté el valor per defecte.
  Future<void> load() async {
    if (_loaded) return;
    try {
      final prefs = _prefs ??= await SharedPreferences.getInstance();
      final next = prefs.getBool(preferenceKey) ?? true;
      _loaded = true;
      if (next == _enabled) return;
      _enabled = next;
      notifyListeners();
    } catch (_) {
      // Sense persistència: l'app continua amb la ubicació activada.
    }
  }

  /// Desa la preferència. Llança [StateError] si no es pot desar.
  Future<void> setEnabled(bool value) async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final saved = await prefs.setBool(preferenceKey, value);
    if (!saved) {
      throw StateError('i18n.locationSaveError');
    }
    _loaded = true;
    if (_enabled == value) return;
    _enabled = value;
    notifyListeners();
  }
}
