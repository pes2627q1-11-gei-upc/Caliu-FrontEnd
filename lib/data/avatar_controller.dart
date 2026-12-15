import 'package:flutter/foundation.dart';

import 'avatar_api.dart';

/// Shared profile photo, so it looks the same everywhere the
/// user appears (H.U #35).
class AvatarController extends ChangeNotifier {
  AvatarController(this._api);

  /// App instance. Tests inject their own.
  static final AvatarController shared = AvatarController(createAvatarApi());

  final AvatarApi _api;

  Uint8List? _bytes;
  bool _uploading = false;

  /// Changes on every load and on clear: stale responses are discarded.
  int _generation = 0;

  /// Current photo, or null if there is none yet.
  Uint8List? get bytes => _bytes;

  bool get isUploading => _uploading;

  /// Reads the photo from the server. If it fails, it stays without a photo.
  Future<void> load() async {
    final generation = ++_generation;
    Uint8List? bytes;
    try {
      bytes = await _api.fetchAvatar();
    } catch (_) {
      bytes = null;
    }
    if (generation != _generation) return;
    _bytes = bytes;
    notifyListeners();
  }

  /// Uploads the new photo and, if it succeeds, replaces the one shown. If it
  /// fails, the previous one is kept and the error is rethrown so the UI
  /// explains it.
  Future<void> upload(Uint8List bytes, {required String contentType}) async {
    if (_uploading) return;
    _uploading = true;
    notifyListeners();
    try {
      await _api.uploadAvatar(bytes, contentType: contentType);
      _bytes = bytes;
    } finally {
      _uploading = false;
      notifyListeners();
    }
  }

  /// Forgets the photo (on sign-out).
  void clear() {
    ++_generation;
    _bytes = null;
    notifyListeners();
  }
}
