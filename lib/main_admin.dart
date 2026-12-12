import 'package:flutter/material.dart';

import 'admin/admin_gate.dart';
import 'data/locale_controller.dart';
import 'main.dart';

/// Punt d'entrada del panell d'administració web (H.U #237, tasca #336).
///
/// `flutter run -d chrome -t lib/main_admin.dart --dart-define-from-file=.env`
///
/// Comparteix el codi i la sessió de l'app; només canvia la pantalla inicial.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await LocaleController.shared.load();
  } catch (_) {
    debugPrint('No s’ha pogut carregar l’idioma; se segueix el dispositiu.');
  }
  runApp(const MyApp(home: AdminGate()));
}
