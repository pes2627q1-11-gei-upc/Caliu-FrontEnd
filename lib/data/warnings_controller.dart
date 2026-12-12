import 'package:flutter/foundation.dart';

import 'auth_session.dart';
import 'warnings_api.dart';

/// Avisos de moderació pendents del compte (tasca #327). Es carreguen en
/// obrir l'app i en iniciar sessió ([UserDataSync]) i la pantalla principal
/// els mostra d'un en un fins que l'usuari els marca com a llegits.
///
/// Els errors no es mostren: si no es poden carregar, l'avís sortirà la
/// propera vegada que s'obri l'app.
class WarningsController extends ChangeNotifier {
  WarningsController(this._api);

  /// Instància de l'app. Els tests n'injecten una de pròpia.
  static final WarningsController shared = WarningsController(
    createWarningsApi(session: AuthSession()),
  );

  final WarningsApi _api;

  List<UserWarning> _pending = const [];

  /// Avisos ja tancats en aquesta sessió, encara que el `PUT` hagi fallat:
  /// una càrrega posterior no els ha de tornar a mostrar.
  final Set<String> _dismissed = {};

  /// Canvia en cada càrrega i en netejar: es descarten respostes antigues.
  int _generation = 0;

  /// Avisos per mostrar, del més antic al més recent.
  List<UserWarning> get pending => _pending;

  Future<void> load() async {
    final generation = ++_generation;
    final List<UserWarning> warnings;
    try {
      warnings = await _api.fetchPendingWarnings();
    } catch (_) {
      return;
    }
    if (generation != _generation) return;
    _pending = List.unmodifiable(
      warnings.where((w) => !_dismissed.contains(w.id)),
    );
    notifyListeners();
  }

  /// L'usuari ha llegit l'avís: desapareix a l'instant i s'informa el
  /// servidor perquè no torni a sortir.
  Future<void> markRead(String warningId) async {
    _dismissed.add(warningId);
    final before = _pending.length;
    _pending = List.unmodifiable(_pending.where((w) => w.id != warningId));
    if (_pending.length != before) notifyListeners();
    try {
      await _api.markWarningRead(warningId);
    } catch (_) {
      // Tornarà a sortir en una altra sessió de l'app.
    }
  }

  /// Oblida els avisos (en tancar o caducar la sessió).
  void clear() {
    ++_generation;
    _dismissed.clear();
    if (_pending.isEmpty) return;
    _pending = const [];
    notifyListeners();
  }
}
