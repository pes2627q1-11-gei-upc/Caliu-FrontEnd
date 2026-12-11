import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

/// Botó «Continua amb Google» de Google Identity Services. Al web és
/// obligatori: el token arriba per `GoogleSignInIdentity.webSignIns`.
Widget googleWebButton() => web.renderButton(
  configuration: web.GSIButtonConfiguration(
    text: web.GSIButtonText.continueWith,
    shape: web.GSIButtonShape.pill,
    size: web.GSIButtonSize.large,
  ),
);
