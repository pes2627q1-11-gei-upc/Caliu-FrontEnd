import 'package:flutter/widgets.dart';

import '../data/locale_controller.dart';

/// Manages a State's subscription to the app language changes.
mixin ReloadOnLocaleChange<T extends StatefulWidget> on State<T> {
  final LocaleController _locales = LocaleController.shared;

  /// Requests the data again in the current language.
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
