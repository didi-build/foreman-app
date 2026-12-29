// Seam: the Team page in the whole app (widget), on the live client with what Foreman's service
// really sends, and on the sample.
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/design/face_strip.dart';
import 'package:foreman_app/design/plan_path.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart' hide Step;

import '../support/fake_service.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

void main() {
  Future<FakeService> openLive(
    WidgetTester tester, {
    Map<String, dynamic>? guide,
  }) async {
    final service = FakeService()..teamGuide = guide;
    final live = service.connect(HandSignIn());
    await openApp(tester, at: '/team', client: live, account: live);
    return service;
  }

  testWidgets('opens from the menu, with everyone and every step', (
    tester,
  ) async {
    await openApp(tester);
    await tap(tester, RegExp('^Menu'));
    await tap(tester, 'Team');
    final strip = find.byType(FaceStrip);
    for (final persona in Persona.values) {
      expect(
        find.descendant(of: strip, matching: find.text(persona.displayName)),
        persona == Persona.team ? findsNothing : findsOneWidget,
      );
    }
    expect(find.text('Only when something you see changes'), findsOneWidget);
  });

  testWidgets('shows a member in place, down to the words the model gets', (
    tester,
  ) async {
    await openLive(tester, guide: serviceTeamGuide);
    await tap(tester, 'Developer');
    expect(find.text('Writes the code and the docs'), findsOneWidget);
    expect(
      find.text(r'50 minutes and $5 each time they start'),
      findsOneWidget,
    );
    final whole = (serviceTeamGuide['texts'] as Map)['developer:code'];
    expect(find.text(whole as String), findsNothing);
    await scrollTo(tester, find.text('When building'));
    await tap(tester, 'When building');
    expect(find.text(whole), findsOneWidget);
  });

  testWidgets('shows one member at a time, and none after a second tap', (
    tester,
  ) async {
    await openApp(tester, at: '/team');
    await tap(tester, 'Quality');
    await tap(tester, 'Designer');
    expect(find.text('Checks the work before it goes on'), findsNothing);
    expect(find.text('Designs everything you see'), findsOneWidget);
    await tap(tester, 'Designer');
    expect(find.text('Designs everything you see'), findsNothing);
  });

  testWidgets('opens a step to what goes in and out, and not a step of Didi', (
    tester,
  ) async {
    await openApp(tester, at: '/team');
    await tap(
      tester,
      'Product: Talk it through\nProduct leads, the others give their view\n'
      'With Designer, Developer, Quality, Platform',
    );
    expect(find.text('Hands over'), findsOneWidget);
    expect(find.text('Your idea'), findsOneWidget);
    await tester.tap(find.text('You tap “Build it”'));
    await tester.pumpAndSettle();
    expect(find.text('Hands over'), findsOneWidget);
  });

  testWidgets('keeps working when Foreman has a member that this app does not '
      'know', (tester) async {
    final members = serviceTeamGuide['members'] as List;
    final path = serviceTeamGuide['path'] as List;
    await openLive(
      tester,
      guide: {
        ...serviceTeamGuide,
        'members': [
          ...members,
          {...members.first as Map, 'id': 'writer'},
        ],
        'path': [
          {...path.first as Map, 'who': 'writer'},
          ...path.skip(1),
        ],
      },
    );
    expect(find.byType(PlanPath), findsOneWidget);
    expect(control(RegExp('^The team: Talk it through')), findsOneWidget);
  });

  testWidgets('says when the team did not load, and tries again', (
    tester,
  ) async {
    final service = await openLive(tester);
    expect(find.text('The team did not load.'), findsOneWidget);
    service.teamGuide = serviceTeamGuide;
    await tap(tester, 'Try again');
    expect(find.byType(PlanPath), findsOneWidget);
  });

  testWidgets('everything Didi can tap is big enough and has a label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openApp(tester, at: '/team');
    await expectTappable(tester);
    await tap(tester, 'Platform');
    await expectTappable(tester);
    await scrollTo(tester, find.text('When something gets stuck'));
    await expectTappable(tester);
    semantics.dispose();
  });

  for (final brightness in Brightness.values) {
    final look = brightness.name;
    testWidgets('looks right in $look', (tester) async {
      await openApp(tester, at: '/team', brightness: brightness);
      await expectScreen(tester, 'team-$look');
      await tap(tester, 'Developer');
      await expectScreen(tester, 'team-member-$look');
      await tap(tester, 'Developer');
      await scrollTo(tester, find.text('Build it'));
      await tap(tester, RegExp('^Developer: Build it'));
      await scrollTo(tester, find.text('When something gets stuck'));
      await expectScreen(tester, 'team-step-$look');
    });
  }

  testWidgets('fits a phone with very large text', (tester) async {
    await openApp(tester, at: '/team', textScale: 2);
    await expectScreen(tester, 'team-large-text');
    await tap(tester, 'Developer');
    expect(tester.takeException(), isNull);
  });
}
