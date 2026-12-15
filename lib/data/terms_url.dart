/// Name of the terms page in each language (`web/legal/`, task #298).
const _termsPagePrefixes = {'ca': 'termes-', 'es': 'terminos-', 'en': 'terms-'};

/// Prefix of the page returned by the backend (the Catalan one).
const _backendTermsPrefix = 'termes-';

/// The terms page of [url] in the language [languageCode].
///
/// `GET /auth/terms` returns the Catalan version (`.../termes-v1.0.html`).
/// Next to it there is the same version in Spanish (`terminos-v1.0.html`) and
/// in English (`terms-v1.0.html`), with the same content. If [url] does not
/// follow this pattern or the language does not have one, it is returned as is.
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
