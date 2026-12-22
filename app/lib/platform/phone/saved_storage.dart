import 'package:flutter/foundation.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SavedStorage implements PhoneStorage {
  const _SavedStorage(this._saved);

  final SharedPreferencesWithCache _saved;

  @override
  String? read(String key) => _saved.getString(key);

  @override
  Future<void> write(String key, String? value) =>
      value == null ? _saved.remove(key) : _saved.setString(key, value);
}

/// What this phone kept, or an empty one that forgets when the phone's storage cannot be read:
/// the app opens either way.
Future<PhoneStorage> openPhoneStorage() async {
  try {
    return _SavedStorage(
      await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(),
      ),
    );
  } on Exception catch (error) {
    debugPrint("Reading this phone's storage failed: $error");
    return MemoryStorage();
  }
}
