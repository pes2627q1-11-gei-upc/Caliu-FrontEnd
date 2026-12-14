import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Clau de l'API de KLIPY per als GIFs del xat d'esdeveniment. Es passa en
/// compilar (també amb `--dart-define-from-file=.env`):
///   flutter run --dart-define=KLIPY_API_KEY=xxxx
///
/// Sense clau, el botó de GIF no es mostra. Els missatges amb GIF que ja hi
/// hagi a la sala es continuen veient igualment.
const klipyApiKey = String.fromEnvironment('KLIPY_API_KEY');

/// API de KLIPY compatible amb Tenor (v2): `featured` (tendències) i `search`.
const klipyApiUrl = 'https://api.klipy.com/v2/';

/// GIFs per pàgina del selector.
const gifPageSize = 24;

/// Un GIF de KLIPY: la vista prèvia (petita, per a la graella) i l'URL que
/// s'envia al xat.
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

  /// Descripció per a l'accessibilitat (pot ser buida).
  final String description;
}

/// Una pàgina de resultats. [next] és el cursor de la pàgina següent, o null
/// si ja no n'hi ha més.
class GifPage {
  const GifPage(this.items, {this.next});

  final List<Gif> items;
  final String? next;
}

/// No s'han pogut obtenir els GIFs (xarxa, clau no vàlida o resposta
/// inesperada). El selector mostra un error genèric amb «Tornar a provar».
class GifApiException implements Exception {
  const GifApiException(this.reason);

  final String reason;

  @override
  String toString() => 'GifApiException: $reason';
}

/// Cerca de GIFs per al xat d'esdeveniment. Es fa directament des de l'app,
/// sense passar pel backend: el missatge que s'envia és només l'URL del GIF.
abstract class GifApi {
  /// GIFs en tendència (quan el camp de cerca és buit).
  Future<GifPage> trending({String? pos});

  /// GIFs que coincideixen amb [query].
  Future<GifPage> search(String query, {String? pos});
}

/// Instància de l'app, o null si no s'ha configurat la clau de KLIPY.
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

  /// Idioma dels resultats en format `xx_YY` (vegeu [klipyLocale]).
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
      // Qualsevol altre error de connexió (p. ex. TLS al mòbil): sense això
      // el selector es quedaria carregant per sempre.
      throw const GifApiException('network');
    }
    if (response.statusCode != 200) {
      throw GifApiException('status ${response.statusCode}');
    }
    try {
      return parseGifPage(jsonDecode(utf8.decode(response.bodyBytes)));
    } catch (_) {
      // JSON mal format o amb tipus inesperats.
      throw const GifApiException('format');
    }
  }
}

/// Llegeix una resposta de KLIPY (`{results: [...], next}`). Es descarten els
/// resultats sense un URL de KLIPY vàlid: si s'enviessin, no es veurien com a
/// GIF a la sala (vegeu [isGifMessage]).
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

    // Al xat, la mida mitjana: la «gif» original pot fer diversos MB.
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
    // L'API retorna "" o "0" quan no hi ha més resultats.
    next: next is String && next.isNotEmpty && next != '0' && items.isNotEmpty
        ? next
        : null,
  );
}

/// Idioma de KLIPY a partir del de l'app.
String klipyLocale(String localeName) =>
    switch (localeName.split(RegExp('[_-]')).first) {
      'ca' => 'ca_ES',
      'es' => 'es_ES',
      _ => 'en_US',
    };

/// Si el text d'un missatge és un GIF: tot el missatge és un sol URL `https`
/// d'un domini de KLIPY. Només aquests es pinten com a imatge, perquè ningú
/// pugui fer carregar a la resta imatges d'altres servidors escrivint-ne
/// l'URL a mà.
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
