import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('totes les claus catalanes tenen traducció en castellà i anglès', () {
    Set<String> keys(String language) {
      final arb = jsonDecode(
        File('lib/l10n/app_$language.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      return arb.keys.where((key) => !key.startsWith('@')).toSet();
    }

    final expected = keys('ca');
    expect(keys('es'), expected);
    expect(keys('en'), expected);
  });
}
