// Seam: the menu and the Work page in the whole app (widget): the router, the pages and the
// client together.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/design/sliding_text.dart';
import 'package:foreman_app/workspace/sample/sample_data.dart';
import 'package:material_ui/material_ui.dart' hide Step;

import '../support/busy_workspace.dart';
import '../support/hand_client.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

/// The menu with everything in it unfolded.
Future<void> openWholeMenu(WidgetTester tester) async {
  await tap(tester, RegExp('^Menu'));
  await tap(tester, 'Open threads');
  await tester.drag(find.byType(Drawer), const Offset(0, -600));
  await tester.pumpAndSettle();
  await tap(tester, '2 quiet projects');
}

/// Brings what a card holds onto the screen.
Future<void> scrollTo(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
}

/// Scrolls the Work page to a folded group and opens it.
Future<void> openGroup(WidgetTester tester, String title) async {
  await tester.dragUntilVisible(
    find.text(title),
    find.byType(ListView).last,
    const Offset(0, -200),
  );
  // Clear of what floats over the end of the page.
  await tester.drag(find.byType(ListView).last, const Offset(0, -400));
  await tester.pumpAndSettle();
  await tap(tester, title);
}

Future<void> backToTop(WidgetTester tester) async {
  await tester.drag(find.byType(ListView).last, const Offset(0, 2000));
  await tester.pumpAndSettle();
}

/// Opens the card of [title] and its form to close it.
Future<void> openCloseForm(WidgetTester tester, String title) async {
  // The card's own title comes before the cards that name it as what they wait for.
  await tester.tap(find.text(title).first);
  await tester.pumpAndSettle();
  await scrollTo(tester, 'Close this plan');
  await tap(tester, 'Close this plan');
}

/// Opens the one plan that needs Didi.
Future<void> openWaiting(WidgetTester tester) =>
    tap(tester, RegExp('^Add a How it works section, needs you'));

void main() {
  testWidgets('reaches every section and project from the menu', (
    tester,
  ) async {
    for (final (label, isQuiet) in [
      ('Work, 1 waiting for you', false),
      ('form-trial\n1 needs you', false),
      ('launchpad', true),
    ]) {
      await openApp(tester);
      await tap(tester, 'Menu, 1 waiting for you');
      if (isQuiet) await tap(tester, '2 quiet projects');
      await tap(tester, label);
      expect(control('Work').hitTestable(), findsOneWidget);
      expect(control('All projects').hitTestable(), findsOneWidget);
    }
  });

  testWidgets('opens a thread in place in the Chat tile, then its chat', (
    tester,
  ) async {
    final thread = RegExp('^Dark theme\\. ');
    await openApp(tester);
    await tap(tester, RegExp('^Menu'));
    expect(control(thread).hitTestable(), findsNothing);
    await tap(tester, 'Open threads');
    await tap(tester, thread);
    expect(control('Thread'), findsNothing);
    await tap(tester, 'Talk about it');
    expect(control('Thread'), findsOneWidget);
    expect(find.text('Dark theme'), findsWidgets);
  });

  testWidgets(
    'opens the same menu from every section, which back leaves for the chat',
    (tester) async {
      for (final page in ['/work', '/insights', '/settings']) {
        await openApp(tester, at: page);
        expect(control(RegExp('^Back')), findsNothing, reason: page);
        await tap(tester, 'Menu, 1 waiting for you');
        expect(
          control(RegExp('^Work, 1')).hitTestable(),
          findsWidgets,
          reason: page,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(control('Main chat'), findsOneWidget, reason: page);
      }
    },
  );

  testWidgets('sorts the open threads by whose turn it is', (tester) async {
    await openApp(tester, client: HandClient(workspace: busyWorkspace()));
    await tap(tester, RegExp('^Menu'));
    expect(find.text('4 wait for you, 7 open'), findsOneWidget);
    await tap(tester, 'Open threads');
    for (final label in [
      'Waiting for you\n4',
      '$longTitle, needs you. 2 answers needed',
      'The team is on it\n1',
      'Insights graphs. Holds up 1 plan. Step 1 of 2',
      'Blocked\n1',
      'Export the graphs. Waits for Insights graphs',
      'Not moving now\n1',
      'Weekly summary. Waiting. Next: Build it',
    ]) {
      expect(control(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('slides a long title in the menu to its end and back once', (
    tester,
  ) async {
    await openApp(tester, client: HandClient(workspace: busyWorkspace()));
    await tap(tester, RegExp('^Menu'));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pump();
    await tester.tap(control('Open threads').hitTestable());
    await tester.pump();
    final title = find.descendant(
      of: find.byType(SlidingText),
      matching: find.text(longTitle),
    );
    final start = tester.getTopLeft(title).dx;
    double moved() => start - tester.getTopLeft(title).dx;

    await tester.pump(const Duration(seconds: 1));
    expect(moved(), closeTo(0, 0.01));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(moved(), greaterThan(0));
    for (var second = 0; second < 20; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(moved(), closeTo(0, 0.01));
  });

  testWidgets('a swipe on a long title moves it and leaves the menu open', (
    tester,
  ) async {
    await openApp(tester, client: HandClient(workspace: busyWorkspace()));
    await tap(tester, RegExp('^Menu'));
    await tap(tester, 'Open threads');
    final title = find.descendant(
      of: find.byType(SlidingText),
      matching: find.text(longTitle),
    );
    final start = tester.getTopLeft(title).dx;
    await tester.dragFrom(
      tester.getTopLeft(title) + const Offset(120, 8),
      const Offset(-60, 0),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title).dx, lessThan(start));
    expect(find.text('Waiting for you').hitTestable(), findsOneWidget);
  });

  testWidgets('folds every project, without a heading, once none needs Didi', (
    tester,
  ) async {
    await openApp(tester, at: '/work');
    await openWaiting(tester);
    await tap(tester, 'Three in a row');
    await tap(tester, 'Menu');
    expect(find.text('Projects'), findsNothing);
    expect(find.text('launchpad').hitTestable(), findsNothing);
    await expectScreen(tester, 'menu-no-project-needs-me');
    await tap(tester, '3 projects');
    expect(find.text('launchpad').hitTestable(), findsOneWidget);
    expect(find.text('form-trial').hitTestable(), findsOneWidget);
  });

  testWidgets('closes the menu with back, Escape or a tap beside it', (
    tester,
  ) async {
    await openApp(tester);
    final projects = find.text('Projects').hitTestable();
    for (final close in <Future<void> Function()>[
      tester.binding.handlePopRoute,
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      () => tester.tapAt(const Offset(360, 400)),
    ]) {
      await tap(tester, RegExp('^Menu'));
      expect(projects, findsOneWidget);
      await close();
      await tester.pumpAndSettle();
      expect(projects, findsNothing);
      expect(control('Main chat'), findsOneWidget);
    }
  });

  testWidgets('clears what needs Didi everywhere once the design is picked', (
    tester,
  ) async {
    await openApp(tester, at: '/work');
    expect(control('form-trial\n1 waiting for you'), findsOneWidget);
    await openWaiting(tester);
    await tap(tester, 'Three in a row');
    expect(find.textContaining('Needs you'), findsNothing);
    expect(control(RegExp('waiting for you')), findsNothing);
  });

  testWidgets('filters by project and keeps the view', (tester) async {
    await openApp(tester, at: '/work');
    expect(find.text('Add a How it works section'), findsOneWidget);
    await tap(tester, 'foreman-app');
    expect(find.text('Add a How it works section'), findsNothing);
    expect(find.text('Weekly cost summary'), findsOneWidget);
  });

  testWidgets('opens one project on its list', (tester) async {
    await openApp(tester, at: '/work?project=form-trial');
    expect(find.text('Add a How it works section'), findsOneWidget);
    expect(find.text('Thank you page'), findsNothing);
    await tap(tester, 'Done 1');
    expect(find.text('Thank you page'), findsOneWidget);
    expect(find.text('Weekly cost summary'), findsNothing);
  });

  testWidgets('still opens the addresses of the pages it replaced', (
    tester,
  ) async {
    for (final old in ['/needs-me', '/plans', '/dashboard']) {
      await openApp(tester, at: '$old?project=form-trial');
      expect(find.text('Work'), findsOneWidget, reason: old);
      expect(find.text('Weekly cost summary'), findsNothing, reason: old);
    }
  });

  testWidgets('goes back from a thread to Work, then to the chat', (
    tester,
  ) async {
    await openApp(tester, at: '/work');
    await tester.tap(find.text('Dark theme').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Talk about it'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Talk about it'));
    await tester.pumpAndSettle();
    expect(control('Thread'), findsOneWidget);
    await tap(tester, RegExp('^Back'));
    expect(find.text('Weekly cost summary'), findsOneWidget);
    await tap(tester, RegExp('^Menu'));
    await tap(tester, RegExp('^Chat'));
    expect(control('Main chat'), findsOneWidget);
  });

  testWidgets('shows each plan once, what needs Didi first', (tester) async {
    await openApp(tester, at: '/work');
    expect(control('Needs you 1'), findsOneWidget);
    expect(control('Active 3\nYou said "Build it"'), findsOneWidget);
    expect(find.text('Add a How it works section'), findsOneWidget);
    expect(find.textContaining('Proposed'), findsNothing);
    expect(find.textContaining('Closed'), findsNothing);
  });

  testWidgets('a blocked plan opens in place, with what it waits for', (
    tester,
  ) async {
    await openApp(tester, at: '/work?project=launchpad');
    await tap(tester, RegExp('^Theme switch in the header'));
    expect(find.text('Waits for'), findsOneWidget);
    expect(
      find.text('It starts by itself once Dark theme is done.'),
      findsOneWidget,
    );
    await tap(tester, 'Dark theme. Holds up 1 plan. Step 4 of 6');
    expect(find.text('Talk about it'), findsNWidgets(2));
    expect(find.text('Work'), findsOneWidget, reason: 'still the same page');
    await scrollTo(tester, 'Start it anyway');
    await tap(tester, 'Start it anyway');
    expect(find.text('Waits for'), findsNothing);
  });

  testWidgets('what holds up a plan names it', (tester) async {
    await openApp(tester, at: '/work?project=launchpad');
    await tap(tester, RegExp('^Dark theme'));
    expect(find.text('Holds up'), findsOneWidget);
    expect(find.text('Theme switch in the header'), findsWidgets);
  });

  testWidgets("asks what to do when a plan waits for one that won't be done", (
    tester,
  ) async {
    final client = stillSample();
    await openApp(tester, client: client, at: '/work?project=launchpad');
    await openCloseForm(tester, 'Dark theme');
    await tap(tester, 'Close it');
    await openApp(tester, client: client, at: '/work');
    expect(
      find.text('launchpad. Not started. Dark theme was stopped'),
      findsOneWidget,
    );
    await tap(tester, RegExp('^Theme switch in the header'));
    await scrollTo(tester, 'Start it anyway');
    await tap(tester, 'Start it anyway');
    expect(
      find.text('launchpad. Not started. Dark theme was stopped'),
      findsNothing,
    );
  });

  testWidgets(
    'closes a plan as done, and opens it again from the end of Work',
    (tester) async {
      await openApp(tester, at: '/work');
      await openCloseForm(tester, 'Dark theme');
      expect(find.textContaining('open steps stop'), findsOneWidget);
      await tap(tester, RegExp('^Already done'));
      await tester.enterText(find.byType(TextField), 'Built it by hand');
      await tap(tester, 'Close it');
      await backToTop(tester);
      expect(control(RegExp('^Active 2')), findsOneWidget);
      expect(find.text('Dark theme'), findsNothing);
      await openGroup(tester, 'Closed 1');
      expect(find.text('Already done, today'), findsOneWidget);
      expect(find.text('Built it by hand'), findsOneWidget);
      await tester.drag(find.byType(ListView).last, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tap(tester, 'Reopen');
      await backToTop(tester);
      expect(control(RegExp('^Active 3')), findsOneWidget);
      expect(find.textContaining('Closed'), findsNothing);
    },
  );

  testWidgets('takes a closed plan back with Undo, as it was', (tester) async {
    await openApp(tester, at: '/work');
    await openCloseForm(tester, 'Add a How it works section');
    await tap(tester, 'Close it');
    expect(control('Needs you 1'), findsNothing);
    await tap(tester, 'Undo');
    expect(control('Needs you 1'), findsOneWidget);
  });

  testWidgets('keeps the plan, and forgets the form, with "Keep it"', (
    tester,
  ) async {
    await openApp(tester, at: '/work');
    await openCloseForm(tester, 'Dark theme');
    await tap(tester, 'Keep it');
    expect(find.text('Close this plan as'), findsNothing);
    expect(find.text('Closed 1'), findsNothing);
    expect(find.text('Talk about it'), findsOneWidget);
  });

  testWidgets('a closed plan leaves the open threads and says so in its own', (
    tester,
  ) async {
    await openApp(tester, at: '/thread/dark-theme');
    await scrollTo(tester, 'Close this plan');
    await tap(tester, 'Close this plan');
    await tap(tester, 'Close it');
    expect(find.text("Won't do, today"), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
    await tap(tester, RegExp('^Back'));
    expect(control(RegExp('Dark theme')), findsNothing);
  });

  testWidgets('offers no way to close what is done', (tester) async {
    await openApp(tester, at: '/work?project=form-trial');
    await tap(tester, 'Done 1');
    await tester.tap(find.text('Thank you page'));
    await tester.pumpAndSettle();
    expect(find.text('Talk about it'), findsOneWidget);
    expect(find.text('Close this plan'), findsNothing);
  });

  testWidgets('keeps what Didi wrote when closing does not go through', (
    tester,
  ) async {
    final client = HandClient(
      workspace: createSampleWorkspace(DateTime.utc(2026, 12, 22, 15)),
      refuses: true,
    );
    await openApp(tester, client: client, at: '/work');
    await openCloseForm(tester, 'Dark theme');
    await tester.enterText(find.byType(TextField), 'Not now');
    await tap(tester, 'Close it');
    expect(client.commands, ['close dark-theme: wontDo Not now']);
    expect(find.textContaining('Try again'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });

  testWidgets('says so when a pick does not go through', (tester) async {
    final client = HandClient(
      workspace: createSampleWorkspace(DateTime.utc(2026, 12, 22, 15)),
      refuses: true,
    );
    await openApp(tester, client: client, at: '/work');
    await openWaiting(tester);
    await tap(tester, 'Three in a row');
    expect(client.commands, ['pick how-it-works: Three in a row']);
    expect(find.textContaining('Try again'), findsOneWidget);
    expect(control('Three in a row'), findsOneWidget);
  });

  testWidgets('everything Didi can tap is big enough and has a label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openApp(tester);
    await openWholeMenu(tester);
    await expectTappable(tester);
    await openApp(tester, at: '/work');
    await expectTappable(tester);
    await openApp(tester, at: '/work?project=launchpad');
    await tap(tester, RegExp('^Theme switch in the header'));
    await expectTappable(tester);
    await openApp(tester, at: '/work');
    await openCloseForm(tester, 'Dark theme');
    await expectTappable(tester);
    await tap(tester, 'Close it');
    await openGroup(tester, 'Closed 1');
    await expectTappable(tester);
    semantics.dispose();
  });

  for (final brightness in Brightness.values) {
    final look = brightness.name;
    testWidgets('looks right in $look', (tester) async {
      await openApp(tester, brightness: brightness);
      await tap(tester, RegExp('^Menu'));
      await expectScreen(tester, 'menu-$look');
      await tap(tester, 'Open threads');
      await tap(tester, '2 quiet projects');
      await expectScreen(tester, 'menu-open-$look');
      await openApp(
        tester,
        brightness: brightness,
        client: HandClient(workspace: busyWorkspace()),
      );
      await tap(tester, RegExp('^Menu'));
      await expectScreen(tester, 'menu-busy-$look');
      await tap(tester, 'Open threads');
      await expectScreen(tester, 'menu-busy-open-$look');
      await tap(tester, RegExp('^Export the graphs'));
      await expectScreen(tester, 'menu-item-open-$look');
      await openApp(tester, brightness: brightness, at: '/work');
      await expectScreen(tester, 'work-$look');
      await openWaiting(tester);
      await expectScreen(tester, 'work-needs-me-$look');
      await openApp(
        tester,
        brightness: brightness,
        at: '/work?project=launchpad',
      );
      await tap(tester, RegExp('^Theme switch in the header'));
      await expectScreen(tester, 'work-blocked-$look');
      await openApp(tester, brightness: brightness, at: '/work');
      await openCloseForm(tester, 'Dark theme');
      await expectScreen(tester, 'work-closing-$look');
      await tap(tester, 'Close it');
      await openGroup(tester, 'Closed 1');
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      await expectScreen(tester, 'work-closed-$look');
    });
  }

  testWidgets('fits a phone with very large text', (tester) async {
    await openApp(tester, textScale: 2);
    await openWholeMenu(tester);
    await expectScreen(tester, 'menu-large-text');
    await openApp(tester, textScale: 2, at: '/work');
    await expectScreen(tester, 'work-large-text');
    await openApp(tester, textScale: 2, at: '/work?project=launchpad');
    await openCloseForm(tester, 'Dark theme');
    await expectScreen(tester, 'work-closing-large-text');
  });
}
