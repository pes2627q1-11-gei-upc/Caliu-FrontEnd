import 'package:flutter/widgets.dart';

import '../data/initial_permissions.dart';

final initialPermissionsRouteObserver = RouteObserver<ModalRoute<dynamic>>();

/// It only asks for permissions with the main screen in front, never under the
/// login.
class InitialPermissionsPrompt extends StatefulWidget {
  const InitialPermissionsPrompt({
    super.key,
    required this.child,
    this.controller,
  });

  final Widget child;
  final InitialPermissions? controller;

  @override
  State<InitialPermissionsPrompt> createState() =>
      _InitialPermissionsPromptState();
}

class _InitialPermissionsPromptState extends State<InitialPermissionsPrompt>
    with RouteAware {
  ModalRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (identical(route, _route)) return;
    initialPermissionsRouteObserver.unsubscribe(this);
    _route = route;
    if (route != null) initialPermissionsRouteObserver.subscribe(this, route);
    _request();
  }

  @override
  void didPopNext() => _request();

  void _request() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (widget.controller ?? InitialPermissions.shared)
          .requestOnce(canRequest: () => mounted && _route?.isCurrent == true)
          .ignore();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    initialPermissionsRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
