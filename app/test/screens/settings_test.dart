// Seam: insights, settings and the log in the whole app (widget): the router, the pages and the
// client together.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/design/amount_section.dart';
import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/line_chart.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:foreman_app/workspace/sample/sample_data.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart' hide Step;

import '../support/hand_client.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

final _sample = createSampleWorkspace(DateTime.utc(2026, 12, 22, 15));

Future<void> scrollBackTo(WidgetTester tester, Finder found) async {
  await tester.ensureVisible(found);
  await tester.pumpAndSettle();
}

/// Scrolls until [found] is at the top of the page, or as near to it as the page goes.
Future<void> showAtTop(WidgetTester tester, Finder found) async {
  await Scrollable.ensureVisible(tester.element(found));
  await tester.pumpAndSettle();
}

/// The amount in dollars under [title].
double _amount(WidgetTester tester, String title) {
  final headline = tester
      .widget<AmountSection>(find.widgetWithText(AmountSection, title))
      .headline;
  return double.parse(headline.substring(1));
}

Brightness lookOf(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).last)).brightness;

void main() {
  testWidgets('shows what everything costs, and opens the models in place', (
    tester,
  ) async {
    await openApp(tester);
    await tap(tester, RegExp('^Menu'));
    await tap(tester, 'Insights');
    // The sample's models cost $42.60, DigitalOcean $54.24 and Cloudflare $5.
    expect(
      find.text(r'You spent $101.84 in 30 days, half of it on servers.'),
      findsOneWidget,
    );
    expect(find.text(r'Servers $54'), findsOneWidget);
    await tap(tester, RegExp('^Foreman\n'));
    expect(find.text(r'Servers $54'), findsNothing, reason: 'opened');
    expect(find.text(r'Most on Nov 26: $4.87'), findsOneWidget);
    expect(find.text(r'$54.24'), findsOneWidget);
    expect(find.text('Spending'), findsNothing);
    await tap(tester, RegExp(r'^Models\n'));
    expect(find.text('Spending'), findsOneWidget);
    expect(
      find.text(
        "From DeepInfra's own bill up to Dec 21. "
        "After that it is Foreman's count.",
      ),
      findsOneWidget,
    );
    expect(find.textContaining('You spent'), findsOneWidget);
    await tap(tester, RegExp(r'^Models\n'));
    expect(find.text('Spending'), findsNothing);
  });

  testWidgets('shows only the projects Didi switches on under Models', (
    tester,
  ) async {
    await openApp(tester, at: '/insights');
    await tap(tester, RegExp('^Foreman\n'));
    await tap(tester, RegExp(r'^Models\n'));
    double spent() => _amount(tester, 'Spending');
    final all = spent();
    await tap(tester, 'form-trial');
    final one = spent();
    await tap(tester, 'launchpad');
    final two = spent();
    expect(one, inExclusiveRange(0, two));
    expect(two, lessThan(all));
    expect(
      find.textContaining("DeepInfra's bill names no project"),
      findsOneWidget,
    );
    await tap(tester, 'form-trial');
    await tap(tester, 'launchpad');
    expect(spent(), all);
  });

  testWidgets('opens the servers and what runs on each', (tester) async {
    await openApp(tester, at: '/insights');
    await scrollTo(tester, control(RegExp('^Platform\n')));
    expect(
      find.text('The servers are idle 9 hours out of 10.'),
      findsOneWidget,
    );
    await tap(tester, RegExp('^Platform\n'));
    await scrollTo(tester, find.text('chat-proxy'));
    expect(
      find.text('Always on. It runs Foreman\'s own services.'),
      findsOneWidget,
    );
    await scrollTo(tester, control('Next: Agents server'));
    await tap(tester, 'Next: Agents server');
    expect(control('Previous: Platform server'), findsOneWidget);
  });

  testWidgets(
    "shows DigitalOcean's bill, and the memory at the hours Didi picks",
    (tester) async {
      await openApp(tester, at: '/insights');
      await tap(tester, RegExp('^Foreman\n'));
      await tap(tester, RegExp(r'^DigitalOcean\n'));
      expect(find.text('Bill for December'), findsOneWidget);
      expect(find.text(r'$38.42'), findsOneWidget);
      expect(find.text(r'$4.42'), findsOneWidget);
      await scrollTo(tester, control(RegExp('^Platform\n')));
      await tap(tester, RegExp('^Platform\n'));
      expect(find.text('1.6 of 4 GB'), findsOneWidget);
      final chart = find.byType(LineChart);
      await tester.ensureVisible(chart);
      await tester.pumpAndSettle();
      // The agents worked at the fifth of the 56 points of the second day. The points start after
      // the words "4 GB".
      const words = 32.0;
      final area = tester.getRect(chart);
      await tester.tapAt(
        area.centerLeft + Offset(words + (area.width - words) * 12.5 / 56, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('2.9 of 4 GB'), findsOneWidget);
      expect(
        find.textContaining('Agents server 83%, Dec'),
        findsOneWidget,
        reason: 'the highest of all days',
      );
      await scrollTo(tester, control('Next: Idle time'));
      await tap(tester, 'Next: Idle time');
      await scrollBackTo(tester, find.text('Idle time'));
      expect(find.text('91%').hitTestable(), findsWidgets);
    },
  );

  testWidgets('says whether the team is set up well, and opens the reasons', (
    tester,
  ) async {
    await openApp(tester, at: '/insights');
    await scrollTo(tester, control(RegExp('^Quality\nI sent back')));
    expect(
      find.text('I sent back 1 in 3 reviews. The team is not set up well yet.'),
      findsOneWidget,
    );
    // The reason is there before the card opens.
    expect(
      find.text(
        '23 of 69 reviews came back, and 25 of 90 Developer runs ended without '
        'a result.',
      ),
      findsOneWidget,
    );
    await tap(tester, RegExp('^Quality\nI sent back'));
    expect(find.text('33%'), findsOneWidget);
    for (final title in ['Runs that finish, by model', 'Cost per persona']) {
      await scrollTo(tester, control('Next: $title'));
      await tap(tester, 'Next: $title');
    }
    expect(control(RegExp('^Next: ')), findsNothing);
    await scrollBackTo(tester, find.text(r'$0.18 a run'));
    expect(find.text(r'$0.18 a run').hitTestable(), findsOneWidget);
  });

  testWidgets('says which model is best for which job, week by week', (
    tester,
  ) async {
    await openApp(tester, at: '/insights');
    await scrollTo(tester, control(RegExp('^The team\n')));
    // The answer is there before the card opens.
    expect(find.text('DeepSeek Flash got 14 of 14'), findsOneWidget);
    await tap(tester, RegExp('^The team\n'));
    for (final title in ['Price of a right answer', 'Week by week']) {
      await scrollTo(tester, control('Next: $title'));
      await tap(tester, 'Next: $title');
    }
    final chart = find.bySemanticsLabel('Right answers by week');
    await showAtTop(tester, chart);
    expect(find.text('Claude'), findsNothing);
    // The fifth week's test failed.
    await tester.tapAt(
      tester.getTopRight(chart) +
          Offset(-tester.getSize(chart).width * 0.3, 40),
    );
    await tester.pumpAndSettle();
    expect(find.text('This week has no results.'), findsOneWidget);
    await tester.tapAt(tester.getTopLeft(chart) + const Offset(50, 40));
    await tester.pumpAndSettle();
    expect(find.text('Claude'), findsOneWidget);
    expect(find.text('7 of 7'), findsOneWidget);
  });

  testWidgets('gives a job another model, and takes it back', (tester) async {
    await openApp(tester, at: '/insights');
    await scrollTo(tester, control(RegExp('^The team\n')));
    await tap(tester, RegExp('^The team\n'));
    final flash = control(RegExp('^DeepSeek Flash\n14 of 14')).first;
    await scrollTo(tester, flash);
    await tap(tester, RegExp('^DeepSeek Flash\n14 of 14'));
    expect(
      find.text(
        'A right answer cost 0.17¢ in the test, and 13¢ with DeepSeek Pro. '
        'What runs now keeps its model. The next run uses DeepSeek Flash.',
      ),
      findsOneWidget,
    );
    await tap(tester, 'Use DeepSeek Flash');
    expect(find.text('Checking work: DeepSeek Flash'), findsOneWidget);
    // The card's own sentence follows.
    expect(find.textContaining('The Developer uses'), findsOneWidget);
    await tap(tester, 'Undo');
    expect(find.textContaining('Quality uses the weakest'), findsOneWidget);
  });

  testWidgets('shows the models of the job that Didi picks', (tester) async {
    await openApp(tester, at: '/insights');
    await scrollTo(tester, control(RegExp('^The team\n')));
    // Three of the seven jobs show before the card opens.
    expect(find.text('And 4 more jobs'), findsOneWidget);
    await tap(tester, RegExp('^The team\n'));
    expect(control(RegExp('^Qwen3 Coder\n')), findsNothing);
    await tester.ensureVisible(control('Writing code'));
    await tap(tester, 'Writing code');
    expect(find.text('Qwen3 Coder'), findsWidgets);
    expect(find.text('6 of 6'), findsWidgets);
  });

  testWidgets('says so when a model does not go through', (tester) async {
    final client = HandClient(workspace: _sample, refuses: true);
    await openApp(tester, client: client, at: '/insights');
    await scrollTo(tester, control(RegExp('^The team\n')));
    await tap(tester, RegExp('^The team\n'));
    await scrollTo(tester, control(RegExp('^DeepSeek Flash\n14 of 14')).first);
    await tap(tester, RegExp('^DeepSeek Flash\n14 of 14'));
    await tap(tester, 'Use DeepSeek Flash');
    expect(client.commands, [
      'use deepseek-ai/DeepSeek-V4.1-Flash-1017 for reviews',
    ]);
    expect(find.text('That did not go through. Try again.'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('shows what a day cost when Didi touches its column', (
    tester,
  ) async {
    await openApp(tester, at: '/insights');
    await tap(tester, RegExp('^Foreman\n'));
    await tap(tester, RegExp(r'^Models\n'));
    expect(find.text(r'Most on Nov 26: $2.90'), findsOneWidget);
    final chart = find.byType(ColumnChart).at(1);
    await tester.ensureVisible(chart);
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getRect(chart).bottomRight - const Offset(2, 40));
    await tester.pumpAndSettle();
    expect(find.text(r'Dec 22: $1.40'), findsOneWidget);
  });

  testWidgets('shows today from the daily reports, and another day on a tap', (
    tester,
  ) async {
    await openApp(tester, at: '/insights');
    await scrollTo(tester, control(RegExp('^Product\n')));
    await tap(tester, RegExp('^Product\n1 thing waits for you'));
    await scrollTo(tester, find.text('Longest wait'));
    expect(find.text('Today, 6:00 AM'), findsOneWidget);
    expect(find.text('1 finding, already on the list'), findsOneWidget);
    expect(find.text('2 days'), findsOneWidget);
    final chart = tester.getRect(find.byType(LineChart));
    await tester.tapAt(chart.centerLeft + const Offset(4, 0));
    await tester.pumpAndSettle();
    expect(find.text('Today, 6:00 AM'), findsNothing);
    expect(find.text('Dec 9, 6:00 AM'), findsOneWidget);
    expect(find.text('Longest wait'), findsOneWidget);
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
    await openApp(tester, at: '/work');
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
    await openApp(tester, client: client, at: '/work');
    expect(find.text('form-trial'), findsNothing);
    expect(find.text('Add a How it works section'), findsNothing);
    await openApp(tester, client: client, at: '/thread/how-it-works');
    expect(control('Thread'), findsNothing);
    await openApp(tester, client: client, at: '/insights');
    await tap(tester, RegExp('^Foreman\n'));
    await tap(tester, RegExp(r'^Models\n'));
    expect(find.text('form-trial'), findsOneWidget);
    await openApp(tester, client: client, at: '/settings');
    await scrollTo(tester, find.text('Archived today'));
    await tap(tester, 'Restore form-trial');
    expect(find.text('Archived'), findsNothing);
    await openApp(tester, client: client, at: '/work');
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
      '/settings',
      '/settings/project/form-trial',
      '/settings/log',
    ]) {
      await openApp(tester, at: page);
      await expectTappable(tester);
    }
    await openApp(tester, at: '/insights');
    await tap(tester, RegExp('^Foreman\n'));
    for (final part in [
      'Models\n',
      'Quality\nI sent back',
      'The team\n',
      'Platform\n',
    ]) {
      await scrollTo(tester, control(RegExp('^$part')));
      await tap(tester, RegExp('^$part'));
      await expectTappable(tester);
      await scrollTo(tester, control(RegExp('^Next: ')).first);
      await expectTappable(tester);
      await scrollBackTo(tester, control(RegExp('^$part')));
      await tap(tester, RegExp('^$part'));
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
      await scrollTo(tester, control(RegExp('^Product\n')));
      await expectScreen(tester, 'insights-end-$look');
      await open('/insights');
      await tap(tester, RegExp('^Foreman\n'));
      await tap(tester, RegExp(r'^DigitalOcean\n'));
      await expectScreen(tester, 'insights-costs-$look');
      await open('/insights');
      await tap(tester, RegExp('^Foreman\n'));
      await tap(tester, RegExp(r'^Models\n'));
      await tap(tester, 'foreman-app');
      await showAtTop(tester, control(RegExp(r'^Models\n')));
      await expectScreen(tester, 'insights-models-$look');
      await open('/insights');
      await scrollTo(tester, control(RegExp('^Platform\n')));
      await tap(tester, RegExp('^Platform\n'));
      await showAtTop(tester, control(RegExp('^Platform\n')));
      await expectScreen(tester, 'insights-memory-$look');
      await tap(tester, 'Next: Idle time');
      await expectScreen(tester, 'insights-idle-$look');
      await showAtTop(tester, control('Next: Agents server'));
      await expectScreen(tester, 'insights-servers-$look');
      await open('/insights');
      await scrollTo(tester, control(RegExp('^Quality\nI sent back')));
      await tap(tester, RegExp('^Quality\nI sent back'));
      await showAtTop(tester, control(RegExp('^Quality\nI sent back')));
      await expectScreen(tester, 'insights-team-$look');
      await open('/insights');
      await scrollTo(tester, control(RegExp('^The team\n')));
      await showAtTop(tester, control(RegExp('^The team\n')));
      await expectScreen(tester, 'insights-model-tests-$look');
      await tap(tester, RegExp('^The team\n'));
      await showAtTop(tester, control(RegExp('^The team\n')));
      await expectScreen(tester, 'insights-model-jobs-$look');
      await tap(tester, RegExp('^DeepSeek Flash\n14 of 14'));
      await expectScreen(tester, 'insights-model-use-$look');
      await tap(tester, RegExp('^DeepSeek Flash\n14 of 14'));
      await scrollTo(tester, control('Next: Price of a right answer'));
      await tap(tester, 'Next: Price of a right answer');
      await showAtTop(tester, control(RegExp('^The team\n')));
      await expectScreen(tester, 'insights-model-prices-$look');
      await scrollTo(tester, control('Next: Week by week'));
      await tap(tester, 'Next: Week by week');
      await showAtTop(tester, control(RegExp('^The team\n')));
      await expectScreen(tester, 'insights-model-weeks-$look');
      await open('/insights');
      await scrollTo(tester, control(RegExp('^Product\n')));
      await tap(tester, RegExp('^Product\n'));
      await showAtTop(tester, control(RegExp('^Product\n')));
      await expectScreen(tester, 'insights-reports-$look');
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
