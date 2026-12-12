import 'package:caliu/l10n/message_code.dart';

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'google_identity.dart';

/// Codi del backend quan la versió dels termes enviada no és la vigent.
const termsVersionMismatchCode = 'TERMS_VERSION_MISMATCH';

/// Codi del backend (403) quan un administrador ha bloquejat el compte
/// (H.U #235, tasques #322 del backend i #325 de l'app).
const accountBlockedCode = 'ACCOUNT_BLOCKED';

class AuthApiException implements Exception {
  const AuthApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;

  /// Codi de l'error del backend (p. ex. [termsVersionMismatchCode]).
  final String? code;

  @override
  String toString() => message;
}

class AuthenticatedProfile {
  const AuthenticatedProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.preferences,
    this.role = 'user',
  });

  final String id;

  /// Pot ser null just després del registre (abans del PATCH /users/me).
  final String? username;
  final String email;
  final List<String> preferences;

  /// Rol del compte (`user` o `admin`, tasca #321 del backend). Els comptes
  /// antics no l'envien i compten com a usuaris normals.
  final String role;

  /// Només `admin` exacte dona accés al panell d'administració (H.U #237).
  bool get isAdmin => role == 'admin';

  factory AuthenticatedProfile.fromJson(dynamic decoded) {
    if (decoded is! Map<String, dynamic> ||
        decoded['id'] is! String ||
        decoded['email'] is! String ||
        decoded['preferences'] is! List ||
        (decoded['preferences'] as List).any((value) => value is! String) ||
        (decoded['username'] != null && decoded['username'] is! String) ||
        (decoded['role'] != null && decoded['role'] is! String)) {
      throw const AuthApiException('i18n.authProfileFormatError');
    }

    return AuthenticatedProfile(
      id: decoded['id'] as String,
      username: decoded['username'] as String?,
      email: decoded['email'] as String,
      preferences: List<String>.from(decoded['preferences'] as List),
      role: decoded['role'] == 'admin' ? 'admin' : 'user',
    );
  }
}

/// Preferències de l'usuari: categories i radi d'activitat (H.U #9).
class UserPreferences {
  const UserPreferences({required this.categories, this.proximitatKm});

  final List<String> categories;

  /// Radi d'activitat en km (tasca #124); null si l'usuari no n'ha triat cap.
  final double? proximitatKm;
}

/// Termes vigents (`GET /auth/terms`): la versió que s'accepta en crear el
/// compte i la pàgina HTTPS on es poden llegir.
class TermsInfo {
  const TermsInfo({required this.version, required this.url});

  final String version;
  final Uri url;
}

class AuthResult {
  const AuthResult({required this.user, required this.token});

  final AuthenticatedProfile user;
  final String token;
}

class AuthApi {
  AuthApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  /// Termes vigents. Un 503 vol dir que el backend no els té configurats.
  Future<TermsInfo> fetchTerms() async {
    final response = await _send('GET', '/auth/terms');
    _requireSuccess(response, 200, 'i18n.registerTermsUnavailable');
    final decoded = _decode(response);
    final version = decoded is Map<String, dynamic> ? decoded['version'] : null;
    final url = decoded is Map<String, dynamic> && decoded['url'] is String
        ? Uri.tryParse(decoded['url'] as String)
        : null;
    if (version is! String ||
        version.isEmpty ||
        url == null ||
        url.scheme != 'https' ||
        url.host.isEmpty) {
      throw const AuthApiException('i18n.registerTermsUnavailable');
    }
    return TermsInfo(version: version, url: url);
  }

  /// El registre crea el compte, la sessió i retorna el perfil autenticat.
  /// [acceptedTermsVersion] és la versió de [fetchTerms] que s'ha acceptat.
  Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
    required String acceptedTermsVersion,
  }) async {
    final trimmedEmail = email.trim();
    final response = await _sendCredentials('/auth/register', {
      'username': username.trim(),
      'email': trimmedEmail,
      'password': password,
      'acceptedTermsVersion': acceptedTermsVersion,
    });
    // Els termes han canviat des que es van carregar: cal tornar-los a acceptar.
    if (response.statusCode == 400 &&
        _errorField(response, 'code') == termsVersionMismatchCode) {
      throw const AuthApiException(
        'i18n.registerTermsOutdated',
        statusCode: 400,
        code: termsVersionMismatchCode,
      );
    }
    _requireSuccess(
      response,
      201,
      'i18n.authCreateAccountError',
      conflictMessage: 'i18n.authAccountConflict',
    );

    return _parseAuthResponse(response, expectedStatus: 201);
  }

  /// Entra amb el compte de Google ([idToken]) a `POST /auth/google`
  /// (H.U #233, tasques #313 del backend i #316/#317 de l'app).
  ///
  /// - Si el compte de Google encara no en té cap a Caliu, llança un
  ///   [AuthApiException] amb [googleRegistrationRequiredCode]: cal repetir-ho
  ///   amb [username] i [acceptedTermsVersion].
  /// - Si ja hi ha un compte amb aquest correu, llança un [AuthApiException]
  ///   amb [googleLinkPasswordCode]: cal repetir-ho amb la [password].
  Future<AuthResult> loginWithGoogle({
    required String idToken,
    String? username,
    String? acceptedTermsVersion,
    String? password,
  }) async {
    final response = await _send(
      'POST',
      '/auth/google',
      body: {
        'idToken': idToken,
        'username': ?username?.trim(),
        'acceptedTermsVersion': ?acceptedTermsVersion,
        'password': ?password,
      },
    );
    final code = _errorField(response, 'code');
    final status = response.statusCode;
    final error = switch (status) {
      409 when code == googleRegistrationRequiredCode =>
        'i18n.googleRegistrationRequired',
      400 when code == termsVersionMismatchCode => 'i18n.registerTermsOutdated',
      403 when code == accountBlockedCode => 'i18n.authAccountBlocked',
      403 => 'i18n.googleLinkWrongPassword',
      401 => 'i18n.googleTokenRejected',
      503 when code == 'TERMS_NOT_CONFIGURED' =>
        'i18n.registerTermsUnavailable',
      503 => 'i18n.googleUnavailable',
      _ => null,
    };
    if (error != null) {
      throw AuthApiException(
        error,
        statusCode: status,
        code: status == 403 && code != accountBlockedCode
            ? googleLinkPasswordCode
            : code,
      );
    }
    // 201 si s'acaba de crear el compte; 200 si ja existia.
    return _parseAuthResponse(
      response,
      expectedStatus: status == 201 ? 201 : 200,
    );
  }

  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    final trimmedIdentifier = identifier.trim();
    final response = await _sendCredentials('/auth/login', {
      trimmedIdentifier.contains('@') ? 'email' : 'identifier':
          trimmedIdentifier,
      'password': password,
    });
    if (response.statusCode == 403 &&
        _errorField(response, 'code') == accountBlockedCode) {
      throw const AuthApiException(
        'i18n.authAccountBlocked',
        statusCode: 403,
        code: accountBlockedCode,
      );
    }
    if (response.statusCode == 400 || response.statusCode == 401) {
      throw AuthApiException(
        'i18n.authIncorrectCredentials',
        statusCode: response.statusCode,
      );
    }
    return _parseAuthResponse(response, expectedStatus: 200);
  }

  Future<http.Response> _send(
    String method,
    String path, {
    String? token,
    Object? body,
  }) async {
    final headers = <String, String>{};
    if (token != null) headers['authorization'] = 'Bearer $token';
    if (body != null) headers['content-type'] = 'application/json';

    try {
      final uri = Uri.parse('$_baseUrl$path');
      final request = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        ),
        'PATCH' => _client.patch(uri, headers: headers, body: jsonEncode(body)),
        'PUT' => _client.put(uri, headers: headers, body: jsonEncode(body)),
        'DELETE' => _client.delete(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        ),
        _ => throw StateError('Mètode HTTP no admès'),
      };
      return await request.timeout(const Duration(seconds: 15));
    } on Exception {
      throw const AuthApiException('i18n.authNetworkError');
    }
  }

  Future<http.Response> _sendCredentials(
    String path,
    Map<String, String> credentials,
  ) => _send('POST', path, body: credentials);

  AuthResult _parseAuthResponse(
    http.Response response, {
    required int expectedStatus,
  }) {
    _requireSuccess(
      response,
      expectedStatus,
      'i18n.authSignInError',
      conflictMessage: 'i18n.authAccountConflict',
    );
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw AuthApiException(
        localMessageCode('authUnexpectedStatus', {
          'status': response.statusCode,
        }),
      );
    }

    if (decoded is! Map<String, dynamic> ||
        decoded['token'] is! String ||
        (decoded['token'] as String).isEmpty ||
        decoded['tokenType'] != 'Bearer' ||
        decoded['expiresIn'] is! num ||
        decoded['user'] is! Map<String, dynamic>) {
      throw const AuthApiException('i18n.authInvalidResponse');
    }

    return AuthResult(
      user: AuthenticatedProfile.fromJson(decoded['user']),
      token: decoded['token'] as String,
    );
  }

  Future<AuthenticatedProfile> fetchProfile(String token) async {
    final response = await _send('GET', '/users/me', token: token);
    _requireSuccess(response, 200, 'i18n.authLoadProfileError');
    return AuthenticatedProfile.fromJson(_decode(response));
  }

  Future<AuthenticatedProfile> updateProfile({
    required String token,
    required String username,
  }) async {
    final response = await _send(
      'PATCH',
      '/users/me',
      token: token,
      body: {'username': username.trim()},
    );
    _requireSuccess(
      response,
      200,
      'i18n.authUpdateProfileError',
      conflictMessage: 'i18n.authUsernameConflict',
    );
    return AuthenticatedProfile.fromJson(_decode(response));
  }

  Future<List<String>> fetchPreferences(String token) async {
    final response = await _send('GET', '/users/me/preferences', token: token);
    _requireSuccess(response, 200, 'i18n.authLoadPreferencesError');
    return _parseStringList(_decode(response), 'preferences');
  }

  Future<List<String>> updatePreferences({
    required String token,
    required List<String> preferences,
  }) async {
    final response = await _send(
      'PUT',
      '/users/me/preferences',
      token: token,
      body: {'preferences': preferences},
    );
    _requireSuccess(response, 200, 'i18n.authSavePreferencesError');
    return _parseStringList(_decode(response), 'preferences');
  }

  /// Categories i radi d'activitat (`GET /users/me/preferences`, H.U #9).
  Future<UserPreferences> fetchUserPreferences(String token) async {
    final response = await _send('GET', '/users/me/preferences', token: token);
    _requireSuccess(response, 200, 'i18n.authLoadPreferencesError');
    return _parseUserPreferences(_decode(response));
  }

  /// Desa les categories i el radi (`null` l'esborra) amb
  /// `PUT /users/me/preferences` (tasques #124 i #123 del backend).
  Future<UserPreferences> saveUserPreferences({
    required String token,
    required List<String> categories,
    required double? proximitatKm,
  }) async {
    final response = await _send(
      'PUT',
      '/users/me/preferences',
      token: token,
      body: {'preferences': categories, 'proximitatKm': proximitatKm},
    );
    _requireSuccess(response, 200, 'i18n.authSavePreferencesError');
    return _parseUserPreferences(_decode(response));
  }

  UserPreferences _parseUserPreferences(dynamic decoded) {
    final categories = _parseStringList(decoded, 'preferences');
    final radius = (decoded as Map<String, dynamic>)['proximitatKm'];
    if (radius != null && radius is! num) {
      throw const AuthApiException('i18n.authPreferencesFormatError');
    }
    return UserPreferences(
      categories: categories,
      proximitatKm: (radius as num?)?.toDouble(),
    );
  }

  Future<List<String>> fetchCategories() async {
    final response = await _send('GET', '/events/categories');
    _requireSuccess(response, 200, 'i18n.authLoadCategoriesError');
    return _parseStringList(_decode(response), 'categories');
  }

  List<String> _parseStringList(dynamic decoded, String key) {
    if (decoded is! Map<String, dynamic> ||
        decoded[key] is! List ||
        (decoded[key] as List).any((value) => value is! String)) {
      throw const AuthApiException('i18n.authPreferencesFormatError');
    }
    return List<String>.from(decoded[key] as List);
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw AuthApiException(
        localMessageCode('authUnexpectedStatus', {
          'status': response.statusCode,
        }),
        statusCode: response.statusCode,
      );
    }
  }

  void _requireSuccess(
    http.Response response,
    int expected,
    String fallback, {
    String? conflictMessage,
  }) {
    if (response.statusCode == expected) return;

    final statusCode = response.statusCode;
    final message = switch (statusCode) {
      400 => _errorField(response, 'error') ?? 'i18n.authReviewInput',
      401 => 'i18n.authSessionInvalid',
      409 =>
        _errorField(response, 'error') ??
            conflictMessage ??
            'i18n.authUsernameConflict',
      429 => 'i18n.authTooManyAttempts',
      500 => 'i18n.authServerError',
      _ => fallback,
    };
    throw AuthApiException(message, statusCode: statusCode);
  }

  String? _errorField(http.Response response, String field) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded[field] is String) {
        return decoded[field] as String;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<void> logout(String token) async {
    final response = await _send('POST', '/auth/logout', token: token);

    if (response.statusCode != 204 && response.statusCode != 401) {
      _requireSuccess(response, 204, 'i18n.authLogoutError');
    }
  }

  /// Elimina el compte i totes les seves dades (`DELETE /users/me`, H.U #33,
  /// tasca #306 del backend). El backend demana tornar a confirmar la
  /// identitat amb la contrasenya (`{ "password" }`): si no és correcta,
  /// respon 403. Un 401 vol dir que la sessió ja no és vàlida i el compte no
  /// s'ha tocat.
  Future<void> deleteAccount(String token, {required String password}) async {
    final response = await _send(
      'DELETE',
      '/users/me',
      token: token,
      body: {'password': password},
    );
    if (response.statusCode == 200) return;
    if (response.statusCode == 403) {
      throw const AuthApiException(
        'i18n.authDeleteAccountWrongPassword',
        statusCode: 403,
      );
    }
    _requireSuccess(response, 204, 'i18n.authDeleteAccountError');
  }
}
