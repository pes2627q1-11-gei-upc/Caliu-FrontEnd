import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// KLIPY API key for the event chat GIFs. It is passed at
/// compile time (also with `--dart-define-from-file=.env`):
///   flutter run --dart-define=KLIPY_API_KEY=xxxx
///
/// Without a key, the GIF button is not shown. GIF messages already
/// in the room are still shown anyway.
const klipyApiKey = String.fromEnvironment('KLIPY_API_KEY');

/// KLIPY API compatible with Tenor (v2): `featured` (trending) and `search`.
const klipyApiUrl = 'https://api.klipy.com/v2/';

/// GIFs per picker page.
const gifPageSize = 24;

/// A KLIPY GIF: the preview (small, for the grid) and the URL that
/// is sent to the chat.
class Gif {
  const Gif({
    required this.id,
    required this.previewUrl,
    required this.url,
    this.description = '',
  });

  final String id;
  final String previewUrl;
  final String url;

  /// Accessibility description (may be empty).
  final String description;
}

/// A results page. [next] is the cursor of the next page, or null
/// if there are no more.
class GifPage {
  const GifPage(this.items, {this.next});

  final List<Gif> items;
  final String? next;
}

/// The GIFs could not be fetched (network, invalid key or unexpected
/// response). The picker shows a generic error with «Tornar a provar».
class GifApiException implements Exception {
  const GifApiException(this.reason);

  final String reason;

  @override
  String toString() => 'GifApiException: $reason';
}

/// GIF search for the event chat. It is done directly from the app,
/// without going through the backend: the message sent is only the GIF URL.
abstract class GifApi {
  /// Trending GIFs (when the search field is empty).
  Future<GifPage> trending({String? pos});

  /// GIFs matching [query].
  Future<GifPage> search(String query, {String? pos});
}

/// App instance, or null if the KLIPY key has not been configured.
GifApi? createGifApi({String localeName = 'ca'}) => klipyApiKey.isEmpty
    ? null
    : KlipyGifApi(apiKey: klipyApiKey, localeName: localeName);

class KlipyGifApi implements GifApi {
  KlipyGifApi({
    required this.apiKey,
    http.Client? client,
    String localeName = 'ca',
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client(),
       locale = klipyLocale(localeName);

  final String apiKey;
  final http.Client _client;

  /// Results language in `xx_YY` format (see [klipyLocale]).
  final String locale;
  final Duration timeout;

  @override
  Future<GifPage> trending({String? pos}) => _get('featured', pos: pos);

  @override
  Future<GifPage> search(String query, {String? pos}) {
    final q = query.trim();
    if (q.isEmpty) return trending(pos: pos);
    return _get('search', query: q, pos: pos);
  }

  Future<GifPage> _get(String endpoint, {String? query, String? pos}) async {
    final cursor = pos == null || pos.isEmpty ? null : pos;
    final uri = Uri.parse('$klipyApiUrl$endpoint').replace(
      queryParameters: {
        'key': apiKey,
        'q': ?query,
        'locale': locale,
        'country': 'ES',
        'limit': '$gifPageSize',
        'media_filter': 'tinygif,mediumgif,gif',
        'contentfilter': 'medium',
        'pos': ?cursor,
      },
    );
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const GifApiException('timeout');
    } on http.ClientException {
      throw const GifApiException('network');
    } catch (_) {
      // Any other connection error (e.g. TLS on the phone): without this
      // the picker would keep loading forever.
      throw const GifApiException('network');
    }
    if (response.statusCode != 200) {
      throw GifApiException('status ${response.statusCode}');
    }
    try {
      return parseGifPage(jsonDecode(utf8.decode(response.bodyBytes)));
    } catch (_) {
      // Malformed JSON or with unexpected types.
      throw const GifApiException('format');
    }
  }
}

/// Reads a KLIPY response (`{results: [...], next}`). Results
/// without a valid KLIPY URL are discarded: if they were sent, they would not
/// show as a GIF in the room (see [isGifMessage]).
GifPage parseGifPage(Object? json) {
  if (json is! Map<String, dynamic>) throw const FormatException('response');
  final results = json['results'];
  if (results is! List) throw const FormatException('results');
  final items = <Gif>[];
  for (final result in results) {
    if (result is! Map<String, dynamic>) continue;
    final formats = result['media_formats'];
    if (formats is! Map<String, dynamic>) continue;
    String? urlOf(String format) {
      final media = formats[format];
      final url = media is Map<String, dynamic> ? media['url'] : null;
      return url is String && isGifMessage(url) ? url : null;
    }

    // In the chat, the medium size: the original «gif» can be several MB.
    final url = urlOf('mediumgif') ?? urlOf('gif') ?? urlOf('tinygif');
    if (url == null) continue;
    final description = result['content_description'] ?? result['title'];
    items.add(
      Gif(
        id: '${result['id'] ?? url}',
        previewUrl: urlOf('tinygif') ?? url,
        url: url,
        description: description is String ? description : '',
      ),
    );
  }
  final next = json['next'];
  return GifPage(
    items,
    // The API returns "" or "0" when there are no more results.
    next: next is String && next.isNotEmpty && next != '0' && items.isNotEmpty
        ? next
        : null,
  );
}

/// KLIPY language from the app's one.
String klipyLocale(String localeName) =>
    switch (localeName.split(RegExp('[_-]')).first) {
      'ca' => 'ca_ES',
      'es' => 'es_ES',
      _ => 'en_US',
    };

/// Whether a message text is a GIF: the whole message is a single `https` URL
/// of a KLIPY domain. Only these are painted as an image, so nobody
/// can make the others load images from other servers by typing their
/// URL by hand.
bool isGifMessage(String? text) {
  if (text == null) return false;
  final value = text.trim();
  if (value.isEmpty || value.contains(RegExp(r'\s'))) return false;
  final uri = Uri.tryParse(value);
  if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
    return false;
  }
  if (uri.hasPort && uri.port != 443) return false;
  final host = uri.host.toLowerCase();
  final isKlipy = host == 'klipy.com' || host.endsWith('.klipy.com');
  return isKlipy && uri.path.length > 1;
}
