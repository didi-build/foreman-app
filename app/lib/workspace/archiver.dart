/// Archives a project's repository on GitHub, or brings it back, from this phone (ADR 0010).
/// [Problem]s say what Didi can do about it.
abstract interface class Archiver {
  /// False in a browser, which can look but not change anything.
  bool get canHoldKey;

  /// Whether this phone has the key for it. Reading works without.
  Future<bool> get isReady;

  /// Takes the key from a file Didi chooses, and keeps it when GitHub accepts it. Null when Didi
  /// backs out.
  Future<Setup?> setUp(String appId);

  /// Removes the key from this phone.
  Future<void> forget();

  Future<bool> isArchived(String repository);

  /// Asks for Didi's fingerprint. Whether it was done: Didi may back out.
  Future<bool> setArchived(String repository, {required bool archived});
}

enum Setup {
  done,

  /// The key works, and its file is still on the phone.
  fileLeft,
}

const _owner = 'didi-build/';

/// Foreman stops working without these.
const _foremansOwn = {
  'didi-build/foreman',
  'didi-build/foreman-app',
  'didi-build/foreman-projects',
  'didi-build/launchpad',
};

/// Whether the phone may archive it, whatever Foreman's service says.
bool mayArchive(String repository) {
  final name = repository.toLowerCase();
  return RegExp(r'^[a-z0-9_-][a-z0-9._-]*$')
          .hasMatch(name.replaceFirst(_owner, '')) &&
      name.startsWith(_owner) &&
      !_foremansOwn.contains(name);
}
