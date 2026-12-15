import 'dart:convert';

/// Local code with arguments, without language or BuildContext in the services.
/// The String representation keeps the existing error interfaces.
String localMessageCode(String code, Map<String, Object?> arguments) =>
    'i18n:${jsonEncode({'code': 'i18n.$code', 'arguments': arguments})}';
