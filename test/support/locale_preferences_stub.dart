import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

/// Double to simulate the results and errors of the language persistence.
class LocalePreferencesStub implements SharedPreferences {
  LocalePreferencesStub({this.code});

  String? code;
  bool failReads = false;
  bool failWrites = false;
  bool throwOnWrite = false;
  Completer<bool>? pendingWrite;

  @override
  String? getString(String key) {
    if (failReads) throw StateError('Error de lectura simulat');
    return code;
  }

  @override
  Future<bool> setString(String key, String value) => _write(value);

  @override
  Future<bool> remove(String key) => _write(null);

  Future<bool> _write(String? value) async {
    if (throwOnWrite) throw StateError('Error d’escriptura simulat');
    final saved = pendingWrite == null
        ? !failWrites
        : await pendingWrite!.future;
    if (saved) code = value;
    return saved;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
