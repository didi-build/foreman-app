// Seam: insights, settings and the log in the whole app (widget): the router, the pages and the
// client together.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/design/column_chart.dart';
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
  testWidgets('shows what each project cost this week', (tester) async {
    await openApp(tester);
    await tap(tester, RegExp('^Menu'));
    await tap(tester, 'Insights');
    await scrollTo(tester, find.text('Costs by project'));
    expect(control(RegExp(r'^Costs by project\n\$5\.62')), findsOneWidget);
    expect(control(RegExp(r'^form-trial\n\$1\.52')), findsOneWidget);
  });

  testWidgets('says whether the team is set up well, and opens the reasons', (
    tester,
  ) async {
    await openApp(tester, at: '/insights');
    await scrollTo(tester, find.text('Team Insights'));
    await tap(tester, RegExp('^Team Insights\nNot yet'));
    expect(
      find.text(
        'Quality sent back 23 of 69 reviews, and 25 of 90 Developer runs '
        'ended without a result.',
      ),
      findsOneWidget,
    );
    expect(find.text('33%'), findsOneWidget);
    await scrollTo(tester, find.text('Runs that finish, by model'));
    expect(control('Qwen3-Coder-480B\n31 of 52'), findsOneWidget);
    await scrollTo(tester, find.text('Cost per persona'));
    expect(find.text(r'$0.18 a run'), findsOneWidget);
    await tap(tester, 'Back');
    expect(find.text('Team Insights'), findsOneWidget);
  });

  testWidgets('shows what everything costs, and opens the models behind it', (
    tester,
  ) async {
    await openApp(tester, at: '/insights');
    // The sample's models cost $42.60, DigitalOcean $48 and Cloudflare $5.
    expect(find.text(r'$95.60'), findsOneWidget);
    expect(find.text(r'Most on Nov 26: $4.67'), findsOneWidget);
    expect(find.text(r'$48.00'), findsOneWidget);
    expect(find.text(r'$42.60'), findsOneWidget);
    await tap(tester, RegExp(r'^Models\n'));
    expect(find.text('Spending'), findsOneWidget);
    await tap(tester, 'Back');
    expect(find.text('All costs'), findsOneWidget);
  });

  testWidgets('opens the servers that the DigitalOcean bill pays for', (
    tester,
  ) async {
    await openApp(tester, at: '/insights');
    await tap(tester, RegExp(r'^DigitalOcean\n'));
    expect(find.text('Platform server'), findsOneWidget);
    expect(find.text('4 GB'), findsNWidgets(2));
    expect(find.text('chat-proxy'), findsOneWidget);
    await scrollTo(tester, find.text('Agents server'));
    await scrollTo(tester, find.text('Weekly model test'));
    await tap(tester, 'Back');
    expect(find.text('All costs'), findsOneWidget);
  });

  testWidgets('shows what a day cost when Didi touches its column', (
    tester,
  ) async {
    await openApp(tester, at: '/insights/models');
    expect(find.text('Spending'), findsOneWidget);
    expect(find.text(r'Most on Nov 26: $2.90'), findsOneWidget);
    expect(
      find.text(
        "From DeepInfra's own bill up to Dec 21. "
        "After that it is Foreman's count.",
      ),
      findsOneWidget,
    );
    final chart = tester.getRect(find.byType(ColumnChart).first);
    await tester.tapAt(chart.bottomRight - const Offset(2, 40));
    await tester.pumpAndSettle();
    expect(find.text(r'Dec 22: $1.40'), findsOneWidget);
  });

  testWidgets('shows the daily reports, newest first', (tester) async {
    await openApp(tester, at: '/insights');
    await scrollTo(tester, control(RegExp('^Daily report')));
    await tap(tester, RegExp('^Daily report\n1 waits for you'));
    expect(find.text('Today, 6:00 AM'), findsOneWidget);
    expect(find.text('1 finding, already on the list'), findsOneWidget);
    expect(find.text('1 of them holds work up'), findsNWidgets(2));
    expect(find.text('2 days'), findsOneWidget);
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

  testWidgets('shows a value outside the short list, and one not set', (
    tester,
  ) async {
    final client = HandClient(
      workspace: _sample.copyWith(
        settings: const OverallSettings(
          paused: false,
          stuckAfterMinutes: null,
          failedTries: 4,
          dailySpendUsd: null,
          docsSites: 3,
        ),
      ),
    );
    await openApp(tester, client: client, at: '/settings');
    expect(find.text('Not set'), findsWidgets);
    expect(find.text('4 tries'), findsOneWidget);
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

  testWidgets('goes from the menu to the settings of one project and back', (
    tester,
  ) async {
    await openApp(tester, at: '/plans');
    await tap(tester, RegExp('^Menu'));
    await tap(tester, 'Settings');
    await scrollTo(tester, find.text('form-trial'));
    await tap(tester, 'form-trial');
    expect(find.text('Always asks you'), findsOneWidget);
    await tap(tester, 'Back');
    expect(control(RegExp('^Menu')), findsOneWidget);
  });

  testWidgets('archives a project everywhere, and Undo brings it back', (
    tester,
  ) async {
    await openApp(tester, at: '/settings/project/form-trial');
    await scrollTo(tester, find.text('Archive this project'));
    await tap(tester, 'Archive this project');
    expect(find.text('form-trial archived'), findsOneWidget);
    await scrollTo(tester, find.text('Archived today'));
    await tap(tester, 'Undo');
    expect(find.text('Archived today'), findsNothing);
    expect(find.text('form-trial'), findsOneWidget);
  });

  testWidgets('an archived project is gone but for its costs, until Didi '
      'restores it', (tester) async {
    final client = stillSample();
    await client.archiveProject('form-trial', archived: true);
    await openApp(tester, client: client, at: '/plans');
    expect(find.text('form-trial'), findsNothing);
    expect(find.text('Add a How it works section'), findsNothing);
    await openApp(tester, client: client, at: '/thread/how-it-works');
    expect(control('Thread'), findsNothing);
    await openApp(tester, client: client, at: '/insights');
    await scrollTo(tester, find.text('form-trial'));
    expect(find.text('form-trial'), findsOneWidget);
    await openApp(tester, client: client, at: '/settings');
    await scrollTo(tester, find.text('Archived today'));
    await tap(tester, 'Restore form-trial');
    expect(find.text('Archived'), findsNothing);
    await openApp(tester, client: client, at: '/plans');
    expect(find.text('Add a How it works section'), findsOneWidget);
  });

  testWidgets('stays on the project when archiving does not go through', (
    tester,
  ) async {
    final client = HandClient(workspace: _sample, refuses: true);
    await openApp(tester, client: client, at: '/settings/project/launchpad');
    await scrollTo(tester, find.text('Archive this project'));
    await tap(tester, 'Archive this project');
    expect(client.commands, ['archive launchpad true']);
    expect(find.textContaining('Try again'), findsOneWidget);
    expect(find.text('Project settings'), findsOneWidget);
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
      '/insights/models',
      '/insights/team',
      '/insights/servers',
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
      await expectScreen(tester, 'insights-$look');
      await scrollTo(tester, control(RegExp('^Daily report')));
      await tap(tester, RegExp('^Daily report'));
      await scrollTo(tester, find.text('Longest wait').first);
      await expectScreen(tester, 'insights-more-$look');
      await open('/insights/team');
      await expectScreen(tester, 'team-$look');
      await scrollTo(tester, find.text('Cost per persona'));
      await expectScreen(tester, 'team-more-$look');
      await open('/insights/servers');
      await expectScreen(tester, 'servers-$look');
      await open('/insights/models');
      await expectScreen(tester, 'models-$look');
      await scrollTo(tester, find.text('Tokens'));
      await expectScreen(tester, 'models-more-$look');
      await open('/settings');
      await expectScreen(tester, 'settings-$look');
      await tap(tester, RegExp('^Tell me when'));
      await expectScreen(tester, 'settings-choosing-$look');
      await open('/settings/project/form-trial');
      await expectScreen(tester, 'settings-project-$look');
      await scrollTo(tester, find.text('Archive this project'));
      await expectScreen(tester, 'settings-archive-$look');
      await tap(tester, 'Archive this project');
      await scrollTo(tester, find.text('Archived today'));
      await expectScreen(tester, 'settings-archived-$look');
      await open('/settings/log');
      await tap(tester, RegExp('developer run stopped'));
      await expectScreen(tester, 'log-$look');
    });
  }

  testWidgets('fits a phone with very large text', (tester) async {
    await openApp(tester, textScale: 2, at: '/settings');
    await expectScreen(tester, 'settings-large-text');
    await openApp(tester, textScale: 2, at: '/insights');
    await expectScreen(tester, 'insights-large-text');
  });
}
