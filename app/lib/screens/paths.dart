/// Where each screen is, on the phone and in the browser's address bar.
abstract final class Paths {
  static const chat = '/';

  static String thread(String workId) => '/thread/$workId';

  /// Every project, or one.
  static String dashboard([String? projectId]) => Uri(
    path: '/dashboard',
    queryParameters: projectId == null ? null : {project: projectId},
  ).toString();

  /// The name of the project in a dashboard's address.
  static const project = 'project';

  /// Where the browser returns to the Android app after signing in (AndroidManifest.xml).
  static const signedIn = '/signed-in';

  static const passkeys = '/settings/passkeys';
  static const insights = '/insights';
  static const modelInsights = '/insights/models';
  static const teamInsights = '/insights/team';
  static const settings = '/settings';
  static const log = '/settings/log';

  static String projectSettings(String projectId) =>
      '/settings/project/$projectId';
}
