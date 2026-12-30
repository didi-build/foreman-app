import 'package:foreman_app/workspace/types.dart';

// What a project's health says in words (Foreman's ADR 0140). Foreman sends facts only.

/// The parts of a project's health that have a tile, in the order of the page.
enum HealthPart {
  updates('Updates'),
  security('Security'),
  codeScan('Code scan');

  const HealthPart(this.title);

  final String title;
}

/// Something broken in a project's repository.
class HealthProblem {
  const HealthProblem({
    required this.project,
    required this.part,
    required this.title,
    required this.page,
  });

  final Project project;

  /// The tile it belongs to. Null for the project's own checks, which have none.
  final HealthPart? part;
  final String title;

  /// Where it is on GitHub.
  final Uri page;

  /// What Didi says in the chat to have it fixed.
  String get request => '$title in ${project.name}. Can you fix it? $page';
}

/// What a small tile says.
class HealthStatus {
  const HealthStatus(
    this.text, {
    this.needsLook = false,
    this.isBroken = false,
  });

  static const fine = HealthStatus('Fine');

  final String text;

  /// Something waits, though nothing is broken.
  final bool needsLook;
  final bool isBroken;
}

/// What is broken in a project, worst first.
List<HealthProblem> problemsOf(Project project) {
  final Project(:health, :repository) = project;
  if (health == null || repository == null) return const [];
  HealthProblem problem(HealthPart? part, String title, String path) =>
      HealthProblem(
        project: project,
        part: part,
        title: title,
        page: _onGitHub(repository, path),
      );
  final failing = [
    for (final pull in health.pullRequests)
      if (pull.passes == false) pull,
  ];
  final kind = failing.every((pull) => pull.isUpdate)
      ? ('An update', 'updates')
      : ('A pull request', 'pull requests');
  return [
    if (health.mainPasses == false)
      problem(null, 'The main code fails its checks', 'commits/main'),
    if (health.securityHoles case final holes? when holes > 0)
      problem(
        HealthPart.security,
        holes == 1 ? 'A known security hole' : '$holes known security holes',
        'security/dependabot',
      ),
    if (health.codeFindings case final found? when found > 0)
      problem(
        HealthPart.codeScan,
        found == 1
            ? 'The code scan found a problem'
            : 'The code scan found $found problems',
        'security/code-scanning',
      ),
    if (failing.length == 1)
      problem(
        HealthPart.updates,
        '${kind.$1} fails its checks',
        'pull/${failing.single.number}',
      ),
    if (failing.length > 1)
      problem(
        HealthPart.updates,
        '${failing.length} ${kind.$2} fail their checks',
        'pulls',
      ),
  ];
}

/// A project in one line, next to the others. Null until Foreman has looked at it.
HealthStatus? statusOf(Project project) {
  final health = project.health;
  if (health == null) return null;
  final problems = problemsOf(project).length;
  if (problems > 0) return HealthStatus('$problems to fix', isBroken: true);
  final pulls = health.pullRequests;
  if (pulls.isEmpty) return HealthStatus.fine;
  final (one, many) = pulls.every((pull) => pull.isUpdate)
      ? ('update', 'updates')
      : ('pull request', 'pull requests');
  return HealthStatus(
    pulls.length == 1 ? '1 $one' : '${pulls.length} $many',
    needsLook: true,
  );
}

/// One part of a project's health. The page says [shown] in large already.
HealthStatus statusOfPart(
  Health health,
  HealthPart part, {
  HealthProblem? shown,
}) => switch (part) {
  HealthPart.updates => _updates(
    health.pullRequests,
    failuresShown: shown?.part == part,
  ),
  HealthPart.security => _count(health.securityHoles),
  HealthPart.codeScan => _count(health.codeFindings),
};

HealthStatus _count(int? found) => switch (found) {
  null => const HealthStatus('Off'),
  0 => HealthStatus.fine,
  final found => HealthStatus('$found to fix', isBroken: true),
};

HealthStatus _updates(List<PullRequest> pulls, {required bool failuresShown}) {
  int count(bool? passes) =>
      pulls.where((pull) => pull.passes == passes).length;
  final failing = count(false);
  final ready = count(true);
  final checking = count(null);
  if (failing > 0 && !failuresShown) {
    return HealthStatus('$failing to fix', isBroken: true);
  }
  if (ready > 0) return HealthStatus('$ready to merge', needsLook: true);
  if (checking > 0) return HealthStatus('$checking in checks');
  return failing > 0
      ? HealthStatus('$failing to fix', needsLook: true)
      : HealthStatus.fine;
}

/// Its title without the "build(deps):" that GitHub puts in front.
String plainTitle(PullRequest pull) {
  final plain = pull.title.replaceFirst(RegExp(r'^\w+(\([^)]*\))?!?:\s*'), '');
  return plain.isEmpty ? pull.title : plain;
}

String checksOf(PullRequest pull) => switch (pull.passes) {
  true => 'Ready to merge',
  false => 'Its checks fail',
  null => 'Its checks are not done',
};

/// The page of a pull request, or null for a project with no known repository.
Uri? pageOf(Project project, PullRequest pull) => switch (project.repository) {
  null => null,
  final repository => _onGitHub(repository, 'pull/${pull.number}'),
};

Uri _onGitHub(String repository, String path) =>
    Uri.https('github.com', '/$repository/$path');
