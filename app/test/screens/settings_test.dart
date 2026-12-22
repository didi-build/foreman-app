// Seam: insights, settings and the log in the whole app (widget): the router, the pages and the
// client together.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:foreman_app/workspace/sample/sample_data.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart' hide Step;

import '../support/hand_client.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

final _sample = createSampleWorkspace(DateTime.utc(2026, 12, 22, 15));

/// Scrolls a page until [found] is on it.
Future<void> scrollTo(WidgetTester tester, Finder found) async {
  await tester.scrollUntilVisible(
    found,
    200,
    scrollable: find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first,
  );
  await tester.pumpAndSettle();
}

Brightness lookOf(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).last)).brightness;

void main() {
  testWidgets('shows what a week cost, by day, persona and project', (
    tester,
  ) async {
    await openApp(tester);
    await tap(tester, RegExp('^Menu'));
    await tap(tester, 'Insights');
    await tap(tester, RegExp(r'^Costs\n\$5\.62'));
    expect(control(RegExp(r'^Today\n\$')), findsOneWidget);
    await tap(tester, 'By persona');
    expect(control(RegExp(r'^Developer\n\$')), findsOneWidget);
    expect(find.text('Foreman'), findsNothing, reason: 'spent nothing');
    await tap(tester, 'By project');
    expect(control(RegExp(r'^launchpad\n\$')), findsOneWidget);

    await tap(tester, 'form-trial');
    expect(control(RegExp(r'^Costs\n\$1\.52')), findsOneWidget);
  });

  testWidgets('shows the daily reports, newest first', (tester) async {
    await openApp(tester, at: '/insights');
    await tap(tester, RegExp('^Daily report\n2 moved forward'));
    expect(find.text('Today, 6:00 AM'), findsOneWidget);
    expect(find.text('1 finding, already on the list'), findsOneWidget);
  });

  testWidgets("pauses everything, which also holds each project's own switch", (
    tester,
  ) async {
    await openApp(tester, at: '/settings');
    await tap(tester, RegExp('^Pause everything'));
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await scrollTo(tester, find.text('launchpad'));
    await tap(tester, 'launchpad');
    final own = tester.widget<Switch>(find.byType(Switch).hitTestable());
    expect(own.value, isTrue);
    expect(own.onChanged, isNull);
    await tap(tester, 'Back');
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('changes a setting from its short list', (tester) async {
    final client = HandClient(workspace: _sample);
    await openApp(tester, client: client, at: '/settings');
    await tap(tester, 'Tell me when a build is stuck, 1 hour');
    await tap(tester, '2 hours');
    expect(client.commands, ['settings']);
  });

  testWidgets('says so when a setting does not go through', (tester) async {
    final client = HandClient(workspace: _sample, refuses: true);
    await openApp(tester, client: client, at: '/settings');
    await tap(tester, RegExp('^Pause everything'));
    expect(find.textContaining('Try again'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('forgets what the team remembers about a project', (
    tester,
  ) async {
    await openApp(tester, at: '/settings/project/form-trial');
    await scrollTo(tester, find.text('Forget this'));
    await tap(tester, 'Forget this');
    expect(find.text('Nothing yet'), findsOneWidget);
  });

  testWidgets('real settings can be read and not changed', (tester) async {
    final client = HandClient(
      workspace: Workspace(
        settingsReadOnly: true,
        today: _sample.today,
        projects: _sample.projects,
        works: _sample.works,
        conversations: _sample.conversations,
        settings: const OverallSettings(
          paused: false,
          stuckAfterMinutes: null,
          failedTries: 4,
          dailySpendUsd: null,
          docsSites: 3,
        ),
        pausedProjectIds: const {},
        costs: const [],
        reports: const [],
        log: const [],
      ),
    );
    await openApp(tester, client: client, at: '/settings');
    expect(find.textContaining('These are the real settings'), findsOneWidget);
    expect(find.text('Not set'), findsWidgets);
    expect(find.text('4 tries'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
  });

  testWidgets('remembers light or dark on this phone', (tester) async {
    final storage = MemoryStorage();
    await openApp(tester, storage: storage, at: '/settings');
    expect(lookOf(tester), Brightness.light);
    await scrollTo(tester, find.text('Light or dark'));
    await tap(tester, 'Light or dark, Same as phone');
    await tap(tester, 'Dark');
    expect(lookOf(tester), Brightness.dark);

    await openApp(tester, storage: storage);
    expect(lookOf(tester), Brightness.dark);
  });

  testWidgets('shows only the problems in the developer log, and copies one', (
    tester,
  ) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    await openApp(tester, at: '/settings');
    await scrollTo(tester, find.text('Developer log'));
    await tap(tester, RegExp('^Developer log'));
    await tap(tester, 'Problems');
    expect(find.text('deployed to staging'), findsNothing);
    await tap(tester, RegExp('developer run stopped'));
    await tap(tester, 'Copy for debugging');
    expect(find.text('Copied'), findsOneWidget);
    expect(copied.single, contains('outcome: budget_exceeded'));
  });

  testWidgets('says so when nothing of a kind was logged', (tester) async {
    await openApp(
      tester,
      client: HandClient(workspace: _sample.copyWith(log: [])),
      at: '/settings/log',
    );
    expect(find.text('Nothing here'), findsOneWidget);
  });

  testWidgets('goes from a project on the dashboard to its settings and back', (
    tester,
  ) async {
    await openApp(tester, at: '/dashboard?project=form-trial');
    await tap(tester, 'Project settings');
    expect(find.text('Always asks you'), findsOneWidget);
    await tap(tester, 'Back');
    expect(find.text('Thank you page'), findsOneWidget);
  });

  testWidgets('says so when a project does not exist', (tester) async {
    await openApp(tester, at: '/settings/project/gone');
    expect(find.text('There is nothing here'), findsOneWidget);
  });

  testWidgets('everything Didi can tap is big enough and has a label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final page in [
      '/insights',
      '/settings',
      '/settings/project/form-trial',
      '/settings/log',
    ]) {
      await openApp(tester, at: page);
      await expectTappable(tester);
    }
    semantics.dispose();
  });

  for (final brightness in Brightness.values) {
    final look = brightness.name;
    testWidgets('looks right in $look', (tester) async {
      Future<void> open(String at) =>
          openApp(tester, brightness: brightness, at: at);

      await open('/insights');
      await tap(tester, RegExp('^Costs'));
      await expectScreen(tester, 'insights-$look');
      await open('/settings');
      await expectScreen(tester, 'settings-$look');
      await tap(tester, RegExp('^Tell me when'));
      await expectScreen(tester, 'settings-choosing-$look');
      await open('/settings/project/form-trial');
      await expectScreen(tester, 'settings-project-$look');
      await open('/settings/log');
      await tap(tester, RegExp('developer run stopped'));
      await expectScreen(tester, 'log-$look');
    });
  }

  testWidgets('fits a phone with very large text', (tester) async {
    await openApp(tester, textScale: 2, at: '/settings');
    await expectScreen(tester, 'settings-large-text');
  });
}
