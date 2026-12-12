import 'package:caliu/data/terms_url.dart';
import 'package:flutter_test/flutter_test.dart';

final _catalan = Uri.parse(
  'https://pes2627q1-11-gei-upc.github.io/Caliu-FrontEnd/legal/termes-v1.0.html',
);

String _localized(String languageCode) =>
    localizedTermsUrl(_catalan, languageCode).toString();

void main() {
  group('Pàgina de termes segons l\'idioma (tasca #298)', () {
    test('en català es manté la del backend', () {
      expect(localizedTermsUrl(_catalan, 'ca'), _catalan);
    });

    test('en castellà obre terminos-', () {
      expect(
        _localized('es'),
        'https://pes2627q1-11-gei-upc.github.io/Caliu-FrontEnd/legal/terminos-v1.0.html',
      );
    });

    test('en anglès obre terms-', () {
      expect(
        _localized('en'),
        'https://pes2627q1-11-gei-upc.github.io/Caliu-FrontEnd/legal/terms-v1.0.html',
      );
    });

    test('conserva la versió de la url del backend', () {
      final next = Uri.parse('https://example.cat/legal/termes-v2.1.html');

      expect(
        localizedTermsUrl(next, 'en'),
        Uri.parse('https://example.cat/legal/terms-v2.1.html'),
      );
    });

    test('un idioma sense pàgina pròpia es queda la del backend', () {
      expect(localizedTermsUrl(_catalan, 'fr'), _catalan);
    });

    test('una url amb un altre nom no es toca', () {
      final other = Uri.parse('https://example.org/terms/v1');

      expect(localizedTermsUrl(other, 'es'), other);
    });
  });
}
