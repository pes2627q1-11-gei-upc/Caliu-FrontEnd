import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config.dart';
import 'auth_session.dart';
import 'avatar_api.dart';

/// Profile photo against the real backend (task #231), replaces
/// [MockAvatarApi].
///
/// - `PUT /users/me/avatar` (multipart, `avatar` field, `image/jpeg` or
///   `image/png`, up to 2 MiB) → `{ avatarUrl }`
/// - `GET /users/me` → `avatarUrl` (absent if there is no photo)
/// - The image is downloaded from `avatarUrl` (`/users/{id}/avatar/{version}`)
class HttpAvatarApi implements AvatarApi {
  HttpAvatarApi({
    http.Client? client,
    String? baseUrl,
    AuthSessionStore? session,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? apiBaseUrl,
       _session = session ?? AuthSession();

  final http.Client _client;
  final String _baseUrl;
  final AuthSessionStore _session;

  static const _timeout = Duration(seconds: 30);

  static const _unauthorized = AvatarApiException(
    'i18n.profilePhotoSessionRequired',
    statusCode: 401,
  );

  static const _offline = AvatarApiException('i18n.profilePhotoNetworkError');

  @override
  Future<Uint8List?> fetchAvatar() async {
    final token = await _readToken();
    final http.Response profile;
    try {
      profile = await _client
          .get(
            Uri.parse('$_baseUrl/users/me'),
            headers: {'authorization': 'Bearer $token'},
          )
          .timeout(_timeout);
    } on Exception {
      throw _offline;
    }
    if (profile.statusCode == 401) throw _unauthorized;
    if (profile.statusCode != 200) {
      throw AvatarApiException(
        'i18n.profilePhotoLoadError',
        statusCode: profile.statusCode,
      );
    }
    final url = _avatarUrl(profile.body);
    if (url == null) return null;

    final http.Response image;
    try {
      image = await _client.get(Uri.parse(url)).timeout(_timeout);
    } on Exception {
      throw _offline;
    }
    // 404: the photo has been replaced or deleted; it stays without a photo.
    if (image.statusCode == 404) return null;
    if (image.statusCode != 200) {
      throw AvatarApiException(
        'i18n.profilePhotoLoadError',
        statusCode: image.statusCode,
      );
    }
    return image.bodyBytes;
  }

  @override
  Future<void> uploadAvatar(
    Uint8List bytes, {
    required String contentType,
  }) async {
    final token = await _readToken();
    final request =
        http.MultipartRequest('PUT', Uri.parse('$_baseUrl/users/me/avatar'))
          ..headers['authorization'] = 'Bearer $token'
          ..files.add(
            http.MultipartFile.fromBytes(
              'avatar',
              bytes,
              filename: contentType == 'image/png'
                  ? 'avatar.png'
                  : 'avatar.jpg',
              // The backend rejects the image if the part does not carry the
              // type.
              contentType: MediaType.parse(contentType),
            ),
          );

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(_timeout),
      );
    } on Exception {
      throw _offline;
    }

    switch (response.statusCode) {
      case 200:
        return;
      case 400:
        throw const AvatarApiException(
          'i18n.profilePhotoInvalid',
          statusCode: 400,
        );
      case 401:
        throw _unauthorized;
      case 413:
        throw const AvatarApiException(
          'i18n.profilePhotoTooLarge',
          statusCode: 413,
        );
    }
    throw AvatarApiException(
      'i18n.profilePhotoUploadError',
      statusCode: response.statusCode,
    );
  }

  Future<String> _readToken() async {
    final String? token;
    try {
      token = await _session.readToken();
    } on Exception {
      throw _unauthorized;
    }
    // Without a session there is no need to even make the request.
    if (token == null || token.isEmpty) throw _unauthorized;
    return token;
  }

  /// `avatarUrl` from `GET /users/me`, completed with the server if it is
  /// relative.
  String? _avatarUrl(String body) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw const AvatarApiException('i18n.profilePhotoResponseError');
    }
    final url = decoded is Map<String, dynamic> ? decoded['avatarUrl'] : null;
    if (url is! String || url.isEmpty) return null;
    if (url.startsWith('http')) return url;
    return '$_baseUrl${url.startsWith('/') ? '' : '/'}$url';
  }
}
