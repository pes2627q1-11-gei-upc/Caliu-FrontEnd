import 'dart:convert';

/// Codi local amb arguments, sense idioma ni BuildContext als serveis.
/// La representació String conserva les interfícies d’error existents.
String localMessageCode(String code, Map<String, Object?> arguments) =>
    'i18n:${jsonEncode({'code': 'i18n.$code', 'arguments': arguments})}';
