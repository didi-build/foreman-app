// Seam: the menu, Needs me and Plans in the whole app (widget): the router, the pages and the
// client together.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/design/sliding_text.dart';
import 'package:foreman_app/design/work_card.dart';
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

void main() {
  testWidgets('reaches every section and project from the menu', (
    tester,
  ) async {
    for (final (label, page, isQuiet) in [
      ('Needs me, 1 waiting for you', 'Needs me', false),
      ('Plans', 'Plans', false),
      ('form-trial\n1 needs you', 'Plans', false),
      ('launchpad', 'Plans', true),
    ]) {
      await openApp(tester);
      await tap(tester, 'Menu, 1 waiting for you');
      if (isQuiet) await tap(tester, '2 quiet projects');
      await tap(tester, label);
      expect(control(page).hitTestable(), findsOneWidget);
      expect(control('All projects').hitTestable(), findsOneWidget);
    }
  });

  testWidgets('opens a thread from the Chat tile', (tester) async {
    final thread = RegExp('^Open thread: Dark theme');
    await openApp(tester);
    await tap(tester, RegExp('^Menu'));
    expect(control(thread).hitTestable(), findsNothing);
    await tap(tester, 'Open threads');
    await tap(tester, thread);
    expect(control('Thread'), findsOneWidget);
    expect(find.text('Dark theme'), findsWidgets);
  });

  testWidgets(
    'opens the same menu from every section, which back leaves for the chat',
    (tester) async {
      for (final page in ['/needs-me', '/plans', '/insights', '/settings']) {
        await openApp(tester, at: page);
        expect(control(RegExp('^Back')), findsNothing, reason: page);
        await tap(tester, 'Menu, 1 waiting for you');
        expect(control('Plans').hitTestable(), findsWidgets, reason: page);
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
      'Open thread: $longTitle, needs you. 2 answers needed',
      'The team is on it\n1',
      'Open thread: Insights graphs. Holds up 1 plan. Step 1 of 2',
      'Blocked\n1',
      'Open thread: Export the graphs. Waits for Insights graphs',
      'Not moving now\n1',
      'Open thread: Weekly summary. Waiting. Next: Build it',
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
    expect(find.text('Projects').hitTestable(), findsOneWidget);
  });

  testWidgets('folds every project once none needs Didi', (tester) async {
    await openApp(tester, at: '/needs-me');
    await tap(tester, 'Three in a row');
    await tap(tester, 'Menu');
    expect(find.text('launchpad').hitTestable(), findsNothing);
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
    await openApp(tester, at: '/needs-me');
    expect(control('form-trial\n1 waiting for you'), findsOneWidget);
    await tap(tester, 'Three in a row');
    expect(find.text('Nothing needs you'), findsOneWidget);
    expect(control(RegExp('waiting for you')), findsNothing);
  });

  testWidgets('filters by project and keeps the view', (tester) async {
    await openApp(tester, at: '/plans');
    expect(find.text('Add a How it works section'), findsOneWidget);
    await tap(tester, 'foreman-app');
    expect(find.text('Add a How it works section'), findsNothing);
    expect(find.text('Weekly cost summary'), findsOneWidget);
  });

  testWidgets('opens one project on its list', (tester) async {
    await openApp(tester, at: '/plans?project=form-trial');
    expect(find.text('Add a How it works section'), findsOneWidget);
    expect(find.text('Thank you page'), findsNothing);
    await tap(tester, 'Done 1');
    expect(find.text('Thank you page'), findsOneWidget);
    expect(find.text('Weekly cost summary'), findsNothing);
  });

  testWidgets('still opens the address of the old Dashboard', (tester) async {
    await openApp(tester, at: '/dashboard');
    expect(find.text('Needs me'), findsOneWidget);
    await openApp(tester, at: '/dashboard?project=form-trial');
    expect(find.text('Plans'), findsOneWidget);
  });

  testWidgets('goes back from a thread to Plans, then to the chat', (
    tester,
  ) async {
    await openApp(tester, at: '/plans');
    await tester.tap(find.text('Dark theme').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Open the thread'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the thread'));
    await tester.pumpAndSettle();
    expect(control('Thread'), findsOneWidget);
    await tap(tester, RegExp('^Back'));
    expect(find.text('Weekly cost summary'), findsOneWidget);
    await tap(tester, RegExp('^Menu'));
    await tap(tester, RegExp('^Chat'));
    expect(control('Main chat'), findsOneWidget);
  });

  testWidgets('the board has a column for each stage and none that is empty', (
    tester,
  ) async {
    await openApp(tester, at: '/plans');
    await tap(tester, 'Board');
    expect(find.text('Active 4'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Done 2').hitTestable(), findsOneWidget);
    expect(find.text('Proposed 0'), findsNothing);
  });

  testWidgets('a blocked plan and the one that holds it up name each other', (
    tester,
  ) async {
    await openApp(tester, at: '/plans?project=launchpad');
    expect(find.text('Holds up'), findsOneWidget);
    expect(find.text('Waits for Dark theme'), findsOneWidget);
    await tap(tester, 'Open thread: Theme switch in the header');
    expect(control('Thread'), findsOneWidget);
    expect(find.text('Blocked'), findsOneWidget);
    await tap(tester, 'Start it anyway');
    expect(find.text('Blocked'), findsNothing);
  });

  testWidgets('says so in Needs me when a pick does not go through', (
    tester,
  ) async {
    final client = HandClient(
      workspace: createSampleWorkspace(DateTime.utc(2026, 12, 22, 15)),
      refuses: true,
    );
    await openApp(tester, client: client, at: '/needs-me');
    await tap(tester, 'Three in a row');
    expect(client.commands, ['pick how-it-works: Three in a row']);
    expect(find.textContaining('Try again'), findsOneWidget);
    expect(find.byType(WorkCard), findsOneWidget);
  });

  testWidgets('everything Didi can tap is big enough and has a label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openApp(tester);
    await openWholeMenu(tester);
    await expectTappable(tester);
    await openApp(tester, at: '/needs-me');
    await expectTappable(tester);
    for (final view in ['List', 'Board']) {
      await openApp(tester, at: '/plans');
      await tap(tester, view);
      await expectTappable(tester);
    }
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
      await openApp(tester, brightness: brightness, at: '/needs-me');
      await expectScreen(tester, 'needs-me-$look');
      await openApp(tester, brightness: brightness, at: '/plans');
      await expectScreen(tester, 'plans-list-$look');
      await tap(tester, 'Board');
      await expectScreen(tester, 'plans-board-$look');
    });
  }

  testWidgets('fits a phone with very large text', (tester) async {
    await openApp(tester, textScale: 2);
    await openWholeMenu(tester);
    await expectScreen(tester, 'menu-large-text');
    await openApp(tester, textScale: 2, at: '/needs-me');
    await expectScreen(tester, 'needs-me-large-text');
  });
}
