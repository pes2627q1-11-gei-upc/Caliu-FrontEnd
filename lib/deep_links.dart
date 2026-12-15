import 'package:flutter/material.dart';

import 'data/share_links_api.dart';
import 'shared_plan_screen.dart';

/// Shared link code if [routeName] is `/s/{code}` (task #346).
/// Android passes the path of the link that opens the app (e.g.
/// `/s/AbC123xYz_`); the full URL is also accepted.
String? shareCodeFromRoute(String? routeName) {
  if (routeName == null) return null;
  final segments = Uri.tryParse(routeName)?.pathSegments ?? const <String>[];
  if (segments.length != 2 || segments.first != 's') return null;
  return isShareCode(segments.last) ? segments.last : null;
}

/// App `onGenerateRoute`: `/s/{code}` links open the shared
/// plan. Other routes do not exist (the app navigates with push).
Route<void>? deepLinkRoute(RouteSettings settings) {
  final code = shareCodeFromRoute(settings.name);
  if (code == null) return null;
  return MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => SharedPlanScreen(code: code),
  );
}
