import 'package:foreman_app/platform/updates/app_release.dart';

/// Newer versions of the installed app. Only Android has them: a browser always loads the newest
/// web version (create_app_updates.dart).
abstract interface class AppUpdates {
  /// The newest version when it is newer than the installed one, or null.
  Future<AppRelease?> newer();

  /// Whether Android can put [release] over the installed app. It cannot when the signing key
  /// changed: the app then has to be removed first.
  Future<bool> installsOver(AppRelease release);

  /// Downloads [release], checks that it is intact and opens Android's install screen.
  /// [onProgress] gets the share downloaded so far, from 0 to 1.
  ///
  /// Throws an [UpdateFailure] when it cannot.
  Future<void> install(
    AppRelease release, {
    required void Function(double) onProgress,
  });

  /// Opens [release]'s file in the browser, for when it cannot be installed over the app.
  Future<void> openInBrowser(AppRelease release);
}

enum UpdateFailureReason {
  /// The download stopped or the server refused it.
  download,

  /// The file is not the one that was released.
  damaged,

  /// Android could not open its install screen.
  installer,
}

class UpdateFailure implements Exception {
  const UpdateFailure(this.reason);

  final UpdateFailureReason reason;

  @override
  String toString() => 'UpdateFailure: ${reason.name}';
}
