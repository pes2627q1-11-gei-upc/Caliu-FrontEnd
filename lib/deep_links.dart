import 'package:flutter/material.dart';

import 'data/share_links_api.dart';
import 'shared_plan_screen.dart';

/// Codi de l'enllaç compartit si [routeName] és `/s/{code}` (tasca #346).
/// Android passa la ruta de l'enllaç que obre l'app (p. ex. `/s/AbC123xYz_`);
/// també s'accepta la URL sencera.
String? shareCodeFromRoute(String? routeName) {
  if (routeName == null) return null;
  final segments = Uri.tryParse(routeName)?.pathSegments ?? const <String>[];
  if (segments.length != 2 || segments.first != 's') return null;
  return isShareCode(segments.last) ? segments.last : null;
}

/// `onGenerateRoute` de l'app: els enllaços `/s/{code}` obren el pla
/// compartit. La resta de rutes no existeixen (l'app navega amb push).
Route<void>? deepLinkRoute(RouteSettings settings) {
  final code = shareCodeFromRoute(settings.name);
  if (code == null) return null;
  return MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => SharedPlanScreen(code: code),
  );
}
