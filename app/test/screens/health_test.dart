// Seam: a project's health on top of the Work page in the whole app (widget): the tiles, what opens
// in place, and the client that takes "Fix it".
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/sample/sample_data.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart' hide Step;

import '../support/hand_client.dart';
import '../support/healthy_project.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

final _workspace = createSampleWorkspace(DateTime.utc(2026, 12, 22, 15));

HandClient _clientWith(List<Project> projects, {bool refuses = false}) =>
    HandClient(
      workspace: _workspace.copyWith(projects: projects, works: const []),
      refuses: refuses,
    );

final _broken = projectWith(
  name: 'Clock',
  codeFindings: null,
  pullRequests: [
    pull(35, passes: false),
    pull(36, title: 'build(deps): Bump the actions-patch group'),
  ],
);

final _alarm = control(RegExp('Fix it'));

void main() {
  testWidgets('shows the worst as one large tile and the rest small', (
    tester,
  ) async {
    final client = _clientWith([
      _broken,
      projectWith(securityHoles: 1),
      projectWith(name: 'Quiet'),
      unseenProject,
    ]);
    await openApp(tester, client: client, at: '/work');
    expect(control('Notes\nA known security hole\nFix it'), findsOneWidget);
    expect(control('Clock\n1 to fix'), findsOneWidget);
    expect(control('Quiet\nFine'), findsOneWidget);
    // The filter has it, and no tile says more than Foreman knows.
    expect(find.text('New'), findsOneWidget);

    await tap(tester, 'Clock\n1 to fix');
    expect(
      control('To fix\nAn update fails its checks\nFix it'),
      findsOneWidget,
    );
    expect(control('Updates\n1 to merge'), findsOneWidget);
    expect(control('Code scan\nOff'), findsOneWidget);
  });

  testWidgets('has no large tile when nothing is broken, and none at all '
      'before Foreman has looked', (tester) async {
    await openApp(tester, client: _clientWith([projectWith()]), at: '/work');
    expect(_alarm, findsNothing);
    expect(control('Notes\nFine'), findsOneWidget);

    await openApp(tester, client: _clientWith([unseenProject]), at: '/work');
    expect(_alarm, findsNothing);
    expect(find.text('Fine'), findsNothing);
    expect(find.text('No plans yet'), findsOneWidget);
  });

  testWidgets('opens each part in place, and its pages on GitHub', (
    tester,
  ) async {
    final opened = <Uri>[];
    await openApp(
      tester,
      client: _clientWith([_broken]),
      at: '/work?project=clock',
      openPage: (page) async => opened.add(page),
    );
    await tap(tester, RegExp('^Updates'));
    await tap(tester, 'Bump the actions-patch group\nReady to merge');
    expect(opened, [Uri.parse('https://github.com/didi-build/clock/pull/36')]);
    await tap(tester, RegExp('^Code scan'));
    expect(find.text('No code scan runs here yet.'), findsOneWidget);
    expect(find.text('Bump the actions-patch group'), findsNothing);
    await tap(tester, RegExp('^Code scan'));
    expect(find.text('No code scan runs here yet.'), findsNothing);
  });

  testWidgets('"Fix it" asks for it in the main chat and goes there', (
    tester,
  ) async {
    final client = _clientWith([_broken]);
    await openApp(tester, client: client, at: '/work');
    await tap(tester, RegExp('Fix it'));
    expect(client.commands, [
      'send main: An update fails its checks in Clock. Can you fix it? '
          'https://github.com/didi-build/clock/pull/35',
    ]);
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
  });

  testWidgets('stays, and says so, when the request does not go through', (
    tester,
  ) async {
    final client = _clientWith([_broken], refuses: true);
    await openApp(tester, client: client, at: '/work');
    await tap(tester, RegExp('Fix it'));
    expect(_alarm.hitTestable(), findsOneWidget);
    expect(find.text('That did not go through. Try again.'), findsOneWidget);
  });

  testWidgets('has a label and room for a finger on every tile', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openApp(tester, client: _clientWith([_broken]), at: '/work');
    await expectTappable(tester);
    await openApp(
      tester,
      client: _clientWith([_broken]),
      at: '/work?project=clock',
    );
    await tap(tester, RegExp('^Updates'));
    await expectTappable(tester);
    semantics.dispose();
  });

  for (final brightness in Brightness.values) {
    final look = brightness.name;
    testWidgets('looks right in $look', (tester) async {
      await openApp(
        tester,
        brightness: brightness,
        at: '/work?project=form-trial',
      );
      await expectScreen(tester, 'work-health-$look');
      await tap(tester, RegExp('^Updates'));
      await expectScreen(tester, 'work-health-open-$look');
    });
  }

  testWidgets('fits a phone with very large text', (tester) async {
    await openApp(tester, at: '/work?project=form-trial', textScale: 2);
    await expectScreen(tester, 'work-health-large-text');
  });
}
