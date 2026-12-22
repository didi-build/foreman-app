import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Short secrets, encrypted with a key that Android keeps in the phone's own hardware.
abstract interface class SecretStorage {
  /// Null when there is none, or when the phone can no longer read it.
  Future<String?> read(String key);

  /// Null removes it.
  Future<void> write(String key, String? value);
}

class KeystoreStorage implements SecretStorage {
  const KeystoreStorage();

  static const _store = FlutterSecureStorage();

  @override
  Future<String?> read(String key) async {
    try {
      return await _store.read(key: key);
    } on Exception catch (error) {
      debugPrint('A stored secret could not be read: ${error.runtimeType}');
      return null;
    }
  }

  @override
  Future<void> write(String key, String? value) => value == null
      ? _store.delete(key: key)
      : _store.write(key: key, value: value);
}
