import 'dart:convert';
import 'dart:io';

import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_localizations_es.dart';
import 'package:caliu/l10n/app_localizations_ca.dart';
import 'package:caliu/l10n/app_localizations_en.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:caliu/l10n/message_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('els codis amb arguments es resolen amb cada idioma', () {
    final message = localMessageCode('authUnexpectedStatus', {'status': 503});
    expect(
      localizeMessage(AppLocalizationsCa(), message),
      'El servidor ha retornat una resposta inesperada (503).',
    );
    expect(
      localizeMessage(AppLocalizationsEn(), message),
      'The server returned an unexpected response (503).',
    );
  });
  test('conserva missatges del backend i codis desconeguts o malformats', () {
    final strings = AppLocalizationsEn();
    for (final message in [
      'Missatge original del backend',
      'i18n.unknown',
      'i18n:{invalid',
      'i18n:{"code":3}',
    ]) {
      expect(localizeMessage(strings, message), message);
    }
  });

  test(
    'tots els codis emesos es tradueixen amb els arguments als tres idiomes',
    () {
      final codePattern = RegExp(r'''['"]i18n\.(\w+)['"]''');
      final argumentPattern = RegExp(r'''localMessageCode\(\s*['"](\w+)['"]''');
      final codes = <String>{};
      for (final file in Directory(
        'lib',
      ).listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart') || file.path.contains('l10n'))
          continue;
        final source = file.readAsStringSync().split('class Mock').first;
        codes.addAll(codePattern.allMatches(source).map((match) => match[1]!));
        codes.addAll(
          argumentPattern.allMatches(source).map((match) => match[1]!),
        );
      }
      expect(codes, isNotEmpty);
      final template = jsonDecode(
        File('lib/l10n/app_ca.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final strings in <AppLocalizations>[
        AppLocalizationsCa(),
        AppLocalizationsEs(),
        AppLocalizationsEn(),
      ]) {
        final arb = jsonDecode(
          File('lib/l10n/app_${strings.localeName}.arb').readAsStringSync(),
        ) as Map<String, dynamic>;
        for (final code in codes) {
          final metadata = template['@$code'] as Map<String, dynamic>;
          final placeholders =
              metadata['placeholders'] as Map<String, dynamic>? ?? {};
          final arguments = <String, Object?>{
            for (final entry in placeholders.entries)
              entry.key: entry.value['type'] == 'String'
                  ? 'sample_${entry.key}'
                  : 7,
          };
          final encoded = arguments.isEmpty
              ? 'i18n.$code'
              : localMessageCode(code, arguments);
          var expected = arb[code] as String;
          for (final entry in arguments.entries) {
            expected = expected.replaceAll('{${entry.key}}', '${entry.value}');
          }
          expect(
            localizeMessage(strings, encoded),
            expected,
            reason: '${strings.localeName}: $code',
          );
        }
      }
    },
  );
}
