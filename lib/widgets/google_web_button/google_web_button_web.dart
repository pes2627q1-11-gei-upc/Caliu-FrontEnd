import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

/// «Continua amb Google» button of Google Identity Services. On the web it is
/// mandatory: the token arrives through `GoogleSignInIdentity.webSignIns`.
Widget googleWebButton() => web.renderButton(
  configuration: web.GSIButtonConfiguration(
    text: web.GSIButtonText.continueWith,
    shape: web.GSIButtonShape.pill,
    size: web.GSIButtonSize.large,
  ),
);
