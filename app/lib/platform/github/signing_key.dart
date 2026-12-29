import 'dart:typed_data';

/// A GitHub App's private key that this phone keeps and never shows.
abstract interface class SigningKey {
  Future<bool> get isHere;

  /// Lets Didi choose the key's file and takes the key in. False when Didi backs out.
  Future<bool> choose();

  /// Deletes the file of [choose]. Whether it is gone.
  Future<bool> removeFile();

  /// Signs with the key (SHA-256 with RSA) after Didi's fingerprint. [reason] is what the phone
  /// shows with it. Null when Didi backs out.
  Future<Uint8List?> sign(Uint8List content, {required String reason});

  Future<void> forget();
}
