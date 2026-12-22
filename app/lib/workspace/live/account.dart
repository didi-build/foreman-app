/// Didi's sign-in, for a client that needs one.
abstract interface class Account {
  /// Opens Google's sign-in. Throws when it cannot.
  Future<void> signIn();

  /// Takes what the browser brought back to the app. A null [code] means Didi went back without
  /// signing in.
  Future<void> finishSignIn(String? code);

  /// Null where this device cannot use passkeys.
  Passkeys? get passkeys;

  /// Ends this phone's or this browser's session. Throws when Foreman did not hear it.
  Future<void> signOut();
}

class Passkey {
  const Passkey({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.lastUsedAt,
  });

  final String id;

  /// The device it was made on.
  final String name;
  final DateTime createdAt;

  /// Null until it is used.
  final DateTime? lastUsedAt;
}

/// Signing in with a fingerprint, a face or the screen lock (Foreman's D-393).
abstract interface class Passkeys {
  /// Does nothing when Didi backs out.
  Future<void> signIn();

  /// Newest first.
  Future<List<Passkey>> list();

  /// Makes one for this device. Whether there is one now: Didi may back out.
  Future<bool> add();

  /// Also signs out the device it is for.
  Future<void> remove(String id);
}

/// The passkeys of this phone or browser. What goes in and comes out is WebAuthn's own JSON.
abstract interface class PasskeyDevice {
  Future<String> get name;

  /// Null when Didi backs out, as below.
  Future<String?> create(String options);

  Future<String?> use(String options);
}

/// How this device signs in and shows who it is: with a cookie in a browser, with a token of its
/// own in the Android app (Foreman's D-589).
abstract interface class SignInWay {
  /// Whether there may be a session. When false, asking for anything is no use.
  bool get mayBeSignedIn;

  /// What each request carries.
  Map<String, String> get headers;

  Future<void> start();

  /// Whether that began a session. Throws when it should have and did not.
  Future<bool> finish(String? code);

  /// Takes a session that began another way. The [token] is null in a browser, which has a cookie.
  Future<void> accept(String? token);

  /// Forgets a session that has ended.
  Future<void> forget();
}
