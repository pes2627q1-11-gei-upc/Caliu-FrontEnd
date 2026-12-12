/// Nom de la pàgina de termes en cada idioma (`web/legal/`, tasca #298).
const _termsPagePrefixes = {'ca': 'termes-', 'es': 'terminos-', 'en': 'terms-'};

/// Prefix de la pàgina que retorna el backend (la catalana).
const _backendTermsPrefix = 'termes-';

/// La pàgina de termes de [url] en l'idioma [languageCode].
///
/// `GET /auth/terms` retorna la versió catalana (`.../termes-v1.0.html`).
/// Al costat hi ha la mateixa versió en castellà (`terminos-v1.0.html`) i en
/// anglès (`terms-v1.0.html`), amb el mateix contingut. Si [url] no segueix
/// aquest patró o l'idioma no en té, es retorna tal qual.
Uri localizedTermsUrl(Uri url, String languageCode) {
  final prefix = _termsPagePrefixes[languageCode];
  final segments = url.pathSegments;
  if (prefix == null ||
      segments.isEmpty ||
      !segments.last.startsWith(_backendTermsPrefix)) {
    return url;
  }
  final page = segments.last.substring(_backendTermsPrefix.length);
  return url.replace(
    pathSegments: [...segments.take(segments.length - 1), prefix + page],
  );
}
