import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local «use my location» preference (task #301).
///
/// The app cannot revoke the system permission: this preference only makes
/// Caliu stop reading the device location.
class LocationPreference extends ChangeNotifier {
  LocationPreference({SharedPreferences? preferences}) : _prefs = preferences;

  /// App instance. Tests inject their own.
  static final LocationPreference shared = LocationPreference();

  static const preferenceKey = 'use_location';

  SharedPreferences? _prefs;
  bool _enabled = true;
  bool _loaded = false;

  /// `true` by default: the device location can be read.
  bool get enabled => _enabled;

  /// Reads the saved value. If it cannot be read, the default value is kept.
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
      // Without persistence: the app continues with location enabled.
    }
  }

  /// Saves the preference. Throws [StateError] if it cannot be saved.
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
