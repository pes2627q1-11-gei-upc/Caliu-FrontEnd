import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'password_reset_api.dart';

/// Password recovery against the real backend (task #232), replaces
/// [MockPasswordResetApi]. No session needed: it is precisely for those who
/// cannot sign in.
///
/// - `POST /auth/forgot-password` → `{ email }`, 202 (whether or not the
///   account exists). 503 if the email service is not configured.
/// - `POST /auth/reset-password` → `{ token, password }`, 204. 400 if the code
///   is invalid or has expired, or if the password is not valid.
/// - Both: 429 when exceeding 5 attempts per IP in 15 minutes.
class HttpPasswordResetApi implements PasswordResetApi {
  HttpPasswordResetApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  static const _rateLimited = PasswordResetException(
    'i18n.passwordResetRateLimited',
    statusCode: 429,
  );

  @override
  Future<void> requestReset(String email) async {
    final response = await _post('/auth/forgot-password', {
      'email': email.trim(),
    });
    switch (response.statusCode) {
      case 202:
        return;
      case 429:
        throw _rateLimited;
      case 503:
        throw const PasswordResetException(
          'i18n.passwordResetUnavailable',
          statusCode: 503,
        );
      case 400:
        throw const PasswordResetException(
          'i18n.passwordResetReviewEmail',
          statusCode: 400,
        );
    }
    throw PasswordResetException(
      'i18n.passwordResetApiSendError',
      statusCode: response.statusCode,
    );
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    final response = await _post('/auth/reset-password', {
      // The email code is lowercase hexadecimal.
      'token': token.trim().toLowerCase(),
      'password': password,
    });
    switch (response.statusCode) {
      case 204:
        return;
      case 429:
        throw _rateLimited;
      case 400:
        throw PasswordResetException(
          _serverMessage(response) ?? 'i18n.passwordResetInvalidCode',
          statusCode: 400,
        );
    }
    throw PasswordResetException(
      'i18n.passwordResetApiChangeError',
      statusCode: response.statusCode,
    );
  }

  Future<http.Response> _post(String path, Map<String, String> body) async {
    try {
      return await _client
          .post(
            Uri.parse('$_baseUrl$path'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
    } on Exception {
      throw const PasswordResetException('i18n.passwordResetNetworkError');
    }
  }

  /// Backend error message (`{ "error": "..." }`), if any.
  String? _serverMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      final error = decoded is Map<String, dynamic> ? decoded['error'] : null;
      if (error is String && error.trim().isNotEmpty) return error.trim();
    } on FormatException {
      // Without a readable message.
    }
    return null;
  }
}
