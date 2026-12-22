/// Didi's sign-in, for a client that needs one.
abstract interface class Account {
  /// Opens Google's sign-in. Throws when it cannot.
  Future<void> signIn();

  /// Takes what the browser brought back to the app. A null [code] means Didi went back without
  /// signing in.
  Future<void> finishSignIn(String? code);

  /// Ends this phone's or this browser's session. Throws when Foreman did not hear it.
  Future<void> signOut();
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

  /// Forgets a session that has ended.
  Future<void> forget();
}
