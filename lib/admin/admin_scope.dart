import 'package:flutter/widgets.dart';

import '../data/auth_api.dart';

/// Context shared by the admin panel (H.U #237): the account that
/// entered it and what to do when the backend stops recognizing it.
class AdminScope extends InheritedWidget {
  const AdminScope({
    super.key,
    required this.admin,
    required this.onAccessLost,
    this.onSignOut,
    required super.child,
  });

  /// Administrator account with which the panel was opened.
  final AuthenticatedProfile admin;

  /// An admin endpoint has responded 401 or 403 (session expired or role
  /// removed): [AdminGate] checks access again.
  final VoidCallback onAccessLost;

  /// Signing out from the panel. Null when the panel was opened from the
  /// app profile, where the session is managed from the Profile tab.
  final VoidCallback? onSignOut;

  static AdminScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdminScope>();

  @override
  bool updateShouldNotify(AdminScope oldWidget) =>
      admin != oldWidget.admin ||
      onAccessLost != oldWidget.onAccessLost ||
      onSignOut != oldWidget.onSignOut;
}
