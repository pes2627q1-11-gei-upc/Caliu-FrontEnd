const _plain = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', //
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', //
  'ç': 'c', 'ñ': 'n', '·': '', '’': "'",
};

/// Text en minúscules i sense accents, per cercar i ordenar els continguts
/// d'ajuda: «Què» i «que» es consideren iguals.
String foldHelpText(String text) {
  final lower = text.toLowerCase();
  final buffer = StringBuffer();
  for (final char in lower.split('')) {
    buffer.write(_plain[char] ?? char);
  }
  return buffer.toString();
}

/// Si [text] conté [query] sense tenir en compte majúscules ni accents. Una
/// cerca buida ho accepta tot.
bool helpTextMatches(String text, String query) {
  final needle = foldHelpText(query.trim());
  return needle.isEmpty || foldHelpText(text).contains(needle);
}
