/// Small texts kept on this phone, or in this browser, after the app closes. Never a secret.
abstract interface class PhoneStorage {
  String? read(String key);

  /// Null removes it.
  Future<void> write(String key, String? value);
}

/// Keeps nothing once the app closes.
class MemoryStorage implements PhoneStorage {
  final _values = <String, String>{};

  @override
  String? read(String key) => _values[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }
}
