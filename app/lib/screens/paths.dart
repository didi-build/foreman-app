/// Where each screen is, on the phone and in the browser's address bar.
abstract final class Paths {
  static const chat = '/';

  static String thread(String workId) => '/thread/$workId';

  /// What waits for Didi, in every project or in one.
  static String needsMe([String? projectId]) => _of('/needs-me', projectId);

  /// Every plan by its stage, in every project or in one.
  static String plans([String? projectId]) => _of('/plans', projectId);

  static String _of(String path, String? projectId) => Uri(
    path: path,
    queryParameters: projectId == null ? null : {project: projectId},
  ).toString();

  /// The name of the project in the addresses above.
  static const project = 'project';

  /// Where the browser returns to the Android app after signing in (AndroidManifest.xml).
  static const signedIn = '/signed-in';

  static const passkeys = '/settings/passkeys';
  static const insights = '/insights';
  static const modelInsights = '/insights/models';
  static const serverInsights = '/insights/servers';
  static const teamInsights = '/insights/team';
  static const settings = '/settings';
  static const log = '/settings/log';

  static String projectSettings(String projectId) =>
      '/settings/project/$projectId';
}
