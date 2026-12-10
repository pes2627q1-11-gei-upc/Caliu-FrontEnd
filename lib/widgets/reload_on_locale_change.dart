import 'package:flutter/widgets.dart';

import '../data/locale_controller.dart';

/// Gestiona la subscripció d'un State als canvis d'idioma de l'app.
mixin ReloadOnLocaleChange<T extends StatefulWidget> on State<T> {
  final LocaleController _locales = LocaleController.shared;

  /// Torna a demanar les dades en l'idioma actual.
  void reloadForLocale();

  @override
  void initState() {
    super.initState();
    _locales.addListener(_localeChanged);
  }

  @override
  void dispose() {
    _locales.removeListener(_localeChanged);
    super.dispose();
  }

  void _localeChanged() {
    if (!mounted) return;
    reloadForLocale();
  }
}
