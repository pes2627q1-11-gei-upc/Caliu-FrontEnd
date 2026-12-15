const _plain = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', //
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', //
  'ç': 'c', 'ñ': 'n', '·': '', '’': "'",
};

/// Lowercase text without accents, to search and sort the help
/// contents: «Què» and «que» are considered equal.
String foldHelpText(String text) {
  final lower = text.toLowerCase();
  final buffer = StringBuffer();
  for (final char in lower.split('')) {
    buffer.write(_plain[char] ?? char);
  }
  return buffer.toString();
}

/// Whether [text] contains [query] ignoring case and accents. An
/// empty search accepts everything.
bool helpTextMatches(String text, String query) {
  final needle = foldHelpText(query.trim());
  return needle.isEmpty || foldHelpText(text).contains(needle);
}
