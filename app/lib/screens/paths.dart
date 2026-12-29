/// Where each screen is, on the phone and in the browser's address bar.
abstract final class Paths {
  static const chat = '/';

  static String thread(String workId) => '/thread/$workId';

  /// Every plan, what waits for Didi first, in every project or in one.
  static String work([String? projectId]) => Uri(
    path: '/work',
    queryParameters: projectId == null ? null : {project: projectId},
  ).toString();

  /// The name of the project in the address above.
  static const project = 'project';

  /// Where the browser returns to the Android app after signing in (AndroidManifest.xml).
  static const signedIn = '/signed-in';

  static const passkeys = '/settings/passkeys';
  static const repositories = '/settings/repositories';
  static const team = '/team';
  static const insights = '/insights';
  static const settings = '/settings';
  static const log = '/settings/log';

  static String projectSettings(String projectId) =>
      '/settings/project/$projectId';
}
