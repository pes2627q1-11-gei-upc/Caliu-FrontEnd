import 'package:flutter/widgets.dart';

import '../data/auth_api.dart';

/// Context compartit pel panell d'administració (H.U #237): el compte que hi
/// ha entrat i què cal fer quan el backend deixa de reconèixer-lo.
class AdminScope extends InheritedWidget {
  const AdminScope({
    super.key,
    required this.admin,
    required this.onAccessLost,
    this.onSignOut,
    required super.child,
  });

  /// Compte d'administrador amb què s'ha obert el panell.
  final AuthenticatedProfile admin;

  /// Un endpoint d'administració ha respost 401 o 403 (sessió caducada o rol
  /// retirat): [AdminGate] torna a comprovar l'accés.
  final VoidCallback onAccessLost;

  /// Tancar la sessió des del panell. Null quan el panell s'ha obert des del
  /// perfil de l'app, on la sessió es gestiona des de la pestanya Perfil.
  final VoidCallback? onSignOut;

  static AdminScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdminScope>();

  @override
  bool updateShouldNotify(AdminScope oldWidget) =>
      admin != oldWidget.admin ||
      onAccessLost != oldWidget.onAccessLost ||
      onSignOut != oldWidget.onSignOut;
}
