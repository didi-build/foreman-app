// Seam: what a project's health says in words (unit), from the facts Foreman sends.
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/health.dart';
import 'package:foreman_app/workspace/types.dart';

import '../support/healthy_project.dart';

void main() {
  test('names what is broken, worst first, with its page and a request', () {
    final project = projectWith(
      mainPasses: false,
      securityHoles: 2,
      codeFindings: 1,
      pullRequests: [pull(35, passes: false), pull(36)],
    );
    const repository = 'https://github.com/didi-build/notes';
    expect(
      [
        for (final HealthProblem(:title, :page) in problemsOf(project))
          (title, '$page'),
      ],
      [
        ('The main code fails its checks', '$repository/commits/main'),
        ('2 known security holes', '$repository/security/dependabot'),
        ('The code scan found a problem', '$repository/security/code-scanning'),
        ('An update fails its checks', '$repository/pull/35'),
      ],
    );
    expect(
      problemsOf(project).last.request,
      'An update fails its checks in Notes. Can you fix it? $repository/pull/35',
    );
    expect(statusOf(project)?.text, '4 to fix');
  });

  test('counts what fails, and tells updates from other pull requests', () {
    String title(List<PullRequest> pulls) =>
        problemsOf(projectWith(pullRequests: pulls)).single.title;
    final failing = pull(1, passes: false);
    final other = pull(2, passes: false, isUpdate: false);
    expect(title([failing, failing]), '2 updates fail their checks');
    expect(title([other]), 'A pull request fails its checks');
    expect(title([failing, other]), '2 pull requests fail their checks');
  });

  test('knows of nothing broken where Foreman has not looked', () {
    final project = projectWith().copyWith();
    expect(problemsOf(project), isEmpty);
    expect(statusOf(project)?.text, 'Fine');
    expect(statusOf(unseenProject), isNull);
    expect(problemsOf(unseenProject), isEmpty);
    // Checks that are not done, and scans that are off, are not problems.
    final unknown = projectWith(
      mainPasses: null,
      securityHoles: null,
      codeFindings: null,
      pullRequests: [pull(1, passes: null)],
    );
    expect(problemsOf(unknown), isEmpty);
    expect(statusOf(unknown)?.text, '1 update');
  });

  test('says each part in a few words', () {
    String updates(List<PullRequest> pulls, {bool failuresShown = false}) {
      final project = projectWith(pullRequests: pulls);
      return statusOfPart(
        project.health!,
        HealthPart.updates,
        shown: failuresShown ? problemsOf(project).first : null,
      ).text;
    }

    final failing = pull(1, passes: false);
    expect(updates([]), 'Fine');
    expect(updates([pull(1), pull(2)]), '2 to merge');
    expect(updates([pull(1, passes: null)]), '1 in checks');
    expect(updates([failing, pull(2)]), '1 to fix');
    // The large tile says it already.
    expect(updates([failing, pull(2)], failuresShown: true), '1 to merge');
    expect(updates([failing], failuresShown: true), '1 to fix');

    String security(int? holes) => statusOfPart(
      projectWith(securityHoles: holes).health!,
      HealthPart.security,
    ).text;
    expect([null, 0, 3].map(security), ['Off', 'Fine', '3 to fix']);
  });

  test('leaves out what GitHub puts before the title of an update', () {
    String plain(String title) => plainTitle(pull(1, title: title));
    expect(plain('build(deps-dev): Bump zod'), 'Bump zod');
    expect(plain('fix!: The form'), 'The form');
    expect(plain('Create a project'), 'Create a project');
    expect(plain('build: '), 'build: ');
  });
}
