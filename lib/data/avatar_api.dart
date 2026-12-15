import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/default_app_localizations.dart';

import 'dart:typed_data';

import 'auth_session.dart';
import 'avatar_http_api.dart';

class AvatarApiException implements Exception {
  const AvatarApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Rules for the **original** file the user picks (before cropping it).
///
/// What is uploaded to the backend is always the 512×512 PNG crop from
/// `SquareCropScreen`, which meets the server rules (JPEG or PNG, up
/// to 2 MiB) even if the original is a WebP or weighs more than 2 MiB.
abstract final class AvatarRules {
  /// Maximum size of the original file the user picks.
  static const maxBytes = 5 * 1024 * 1024;

  static const allowedContentTypes = {'image/jpeg', 'image/png', 'image/webp'};

  static const _extensions = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  /// MIME type from the file name, or null if it is not allowed.
  static String? contentTypeFor(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0) return null;
    return _extensions[fileName.substring(dot + 1).toLowerCase()];
  }

  /// Error message if the file does not meet the rules; null if it is valid.
  static String? validate({
    required String fileName,
    required int sizeBytes,
    AppLocalizations? strings,
  }) {
    strings ??= defaultAppLocalizations;
    if (contentTypeFor(fileName) == null) {
      return strings.profilePhotoFormatInvalid;
    }
    if (sizeBytes > maxBytes) {
      return strings.profilePhotoOriginalTooLarge;
    }
    return null;
  }
}

/// Profile photo of the authenticated user (H.U #35).
///
/// Backend endpoints (OpenAPI), see [HttpAvatarApi]:
/// - `PUT /users/me/avatar` (multipart, `avatar` field, JPEG or PNG up to
///   2 MiB) → `{ "avatarUrl" }`; replaces the previous one. 400 if the image is
///   not
///   valid, 413 if it is too large, 401 without a valid JWT
/// - `GET /users/me` includes `avatarUrl`
abstract interface class AvatarApi {
  /// Current photo, or null if there is none yet.
  Future<Uint8List?> fetchAvatar();

  /// Uploads [bytes] (already cropped square) and replaces the previous one.
  Future<void> uploadAvatar(Uint8List bytes, {required String contentType});
}

/// Instance used by the app: the real backend (task #231).
AvatarApi createAvatarApi({AuthSessionStore? session}) =>
    HttpAvatarApi(session: session);

/// In-memory implementation, for tests.
class MockAvatarApi implements AvatarApi {
  MockAvatarApi({
    this.session,
    Uint8List? initial,
    this.latency = const Duration(milliseconds: 500),
  }) : _avatar = initial;

  /// If null, the session is not checked.
  final AuthSessionStore? session;

  /// Artificial delay to simulate the upload (zero in tests).
  final Duration latency;

  Uint8List? _avatar;

  @override
  Future<Uint8List?> fetchAvatar() async {
    await _simulateRequest();
    return _avatar;
  }

  @override
  Future<void> uploadAvatar(
    Uint8List bytes, {
    required String contentType,
  }) async {
    await _simulateRequest();
    if (!AvatarRules.allowedContentTypes.contains(contentType)) {
      throw const AvatarApiException(
        'Format no permès. Tria una imatge JPG, PNG o WebP.',
        statusCode: 400,
      );
    }
    if (bytes.length > AvatarRules.maxBytes) {
      throw const AvatarApiException(
        'La imatge és massa gran. La mida màxima és de 5 MB.',
        statusCode: 413,
      );
    }
    _avatar = bytes;
  }

  Future<void> _simulateRequest() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final session = this.session;
    if (session == null) return;
    final token = await session.readToken();
    if (token == null || token.isEmpty) {
      throw const AvatarApiException(
        'Cal iniciar sessió per canviar la foto de perfil',
        statusCode: 401,
      );
    }
  }
}
