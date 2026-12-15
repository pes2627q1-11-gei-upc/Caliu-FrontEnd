import 'package:flutter/material.dart';

import 'admin/admin_gate.dart';
import 'data/locale_controller.dart';
import 'main.dart';

/// Entry point of the web admin panel (H.U #237, task #336).
///
/// `flutter run -d chrome -t lib/main_admin.dart --dart-define-from-file=.env`
///
/// It shares the app's code and session; only the initial screen changes.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await LocaleController.shared.load();
  } catch (_) {
    debugPrint('No s’ha pogut carregar l’idioma; se segueix el dispositiu.');
  }
  runApp(const MyApp(home: AdminGate()));
}
