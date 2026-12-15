import 'dart:math';

import 'password_reset_http_api.dart';

class PasswordResetException implements Exception {
  const PasswordResetException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// Too many requests (rate limit).
  bool get isRateLimited => statusCode == 429;

  /// The token is not valid, has expired or has already been used.
  bool get isInvalidToken => statusCode == 400;

  @override
  String toString() => message;
}

/// The backend sends the recovery code via the Gmail API.
/// Recovery is enabled by default and can be disabled with
/// `--dart-define=PASSWORD_RESET=false`.
const passwordResetAvailable = bool.fromEnvironment(
  'PASSWORD_RESET',
  defaultValue: true,
);

/// Password recovery by email (H.U #57).
///
/// Backend endpoints (OpenAPI), see [HttpPasswordResetApi]:
/// - `POST /auth/forgot-password` → body `{ "email" }`. Responds 202 whether
///   or not the account exists, so it does not reveal which emails exist; 503
///   if the email
///   service is not configured.
/// - `POST /auth/reset-password` → body `{ "token", "password" }`. 400 if
///   the code is not valid, has expired or has already been used.
/// - Both with rate limit: 429 if exceeded.
abstract interface class PasswordResetApi {
  /// Requests the email with the reset token to be sent.
  Future<void> requestReset(String email);

  /// Changes the password with the [token] received by email.
  Future<void> resetPassword({required String token, required String password});
}

/// Instance used by the app: the real backend (task #232).
PasswordResetApi createPasswordResetApi() => HttpPasswordResetApi();

/// In-memory implementation, for tests. It simulates existing
/// accounts, token expiry, single-use tokens
/// and the rate limit.
class MockPasswordResetApi implements PasswordResetApi {
  MockPasswordResetApi({
    Set<String>? accounts,
    Map<String, DateTime>? tokens,
    this.tokenLifetime = const Duration(minutes: 30),
    this.maxRequestsPerWindow = 5,
    this.rateLimitWindow = const Duration(minutes: 15),
    this.latency = const Duration(milliseconds: 300),
    DateTime Function()? clock,
  }) : _accounts = {...(accounts ?? sampleAccounts)},
       _tokens = {...?tokens},
       _clock = clock ?? DateTime.now;

  final Set<String> _accounts;

  /// Token → moment it expires.
  final Map<String, DateTime> _tokens;
  final Set<String> _usedTokens = {};
  final List<DateTime> _requests = [];

  final Duration tokenLifetime;
  final int maxRequestsPerWindow;
  final Duration rateLimitWindow;

  /// Artificial delay to simulate the network (zero in tests).
  final Duration latency;
  final DateTime Function() _clock;

  /// Last token "sent by email" (for tests and trials).
  String? lastIssuedToken;

  @override
  Future<void> requestReset(String email) async {
    await _simulateRequest();
    final normalized = email.trim().toLowerCase();
    // If the account does not exist, the response is the same but nothing is
    // sent.
    if (!_accounts.contains(normalized)) return;
    final token = _newToken();
    _tokens[token] = _clock().add(tokenLifetime);
    lastIssuedToken = token;
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await _simulateRequest();
    final cleanToken = token.trim();
    final expiresAt = _tokens[cleanToken];
    if (expiresAt == null) {
      throw const PasswordResetException(
        'El codi no és vàlid. Comprova que l\'has copiat sencer.',
        statusCode: 400,
      );
    }
    if (_usedTokens.contains(cleanToken)) {
      throw const PasswordResetException(
        'Aquest codi ja s\'ha fet servir. Demana\'n un de nou.',
        statusCode: 400,
      );
    }
    if (!_clock().isBefore(expiresAt)) {
      throw const PasswordResetException(
        'El codi ha caducat. Demana\'n un de nou.',
        statusCode: 400,
      );
    }
    _usedTokens.add(cleanToken);
  }

  Future<void> _simulateRequest() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final now = _clock();
    _requests.removeWhere((at) => now.difference(at) >= rateLimitWindow);
    if (_requests.length >= maxRequestsPerWindow) {
      throw const PasswordResetException(
        'Massa intents. Espera uns minuts i torna-ho a provar.',
        statusCode: 429,
      );
    }
    _requests.add(now);
  }

  static final _random = Random.secure();

  String _newToken() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(
      8,
      (_) => alphabet[_random.nextInt(alphabet.length)],
    ).join();
  }
}

/// Mocked accounts that can receive the recovery email.
const sampleAccounts = {'prova@example.cat'};
