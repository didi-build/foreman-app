// Seam: the update notice in the running app, with the updates replaced (widget).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/design/notice_pill.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:foreman_app/platform/updates/update_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_updates.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

final offer = find.textContaining('Update to');

void main() {
  late FakeUpdates updates;

  setUp(() => updates = FakeUpdates());

  Future<void> open(WidgetTester tester) async {
    await openApp(tester, updates: updates);
  }

  testWidgets('shows nothing when this is the newest version', (tester) async {
    await open(tester);
    expect(updates.checks, 1);
    expect(offer, findsNothing);
  });

  testWidgets('shows nothing with no signal, and never on the web', (
    tester,
  ) async {
    updates.noSignal = true;
    await open(tester);
    expect(offer, findsNothing);

    await openApp(tester);
    expect(offer, findsNothing);
  });

  testWidgets(
    'offers a newer version, downloads it when asked and hands it to Android',
    (tester) async {
      updates
        ..offer = release()
        ..download = Completer();
      await open(tester);
      expect(find.text('Update to 0.1.7 (16 MB)'), findsOneWidget);
      expect(updates.installed, isEmpty, reason: 'nothing downloads by itself');

      await tester.tap(offer);
      await tester.pump();
      updates.progress(0.42);
      await tester.pump();
      expect(find.text('Downloading 0.1.7, 42%'), findsOneWidget);
      await tester.tap(find.text('Downloading 0.1.7, 42%'));

      updates.download!.complete();
      await tester.pumpAndSettle();
      expect(updates.installed, [7]);
      // Didi may close Android's install screen, so the offer stays.
      expect(offer, findsOneWidget);
    },
  );

  testWidgets('says what went wrong and offers another try', (tester) async {
    updates
      ..offer = release()
      ..download = Completer();
    await open(tester);
    await tester.tap(offer);
    await tester.pump();
    updates.download!.completeError(
      const UpdateFailure(UpdateFailureReason.download),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Download stopped'), findsOneWidget);

    updates.download = null;
    await tester.tap(find.textContaining('Try again'));
    await tester.pump();
    expect(updates.installed, [7]);
  });

  testWidgets('with a new signing key, sends Didi to the file in the browser', (
    tester,
  ) async {
    updates
      ..offer = release()
      ..sameSigner = false;
    await open(tester);
    expect(find.textContaining('remove this app'), findsOneWidget);
    await tester.tap(find.textContaining('Tap to download it'));
    await tester.pump();
    expect(updates.openedInBrowser, [7]);
    expect(updates.installed, isEmpty);
  });

  testWidgets('the cross hides the pill and downloads nothing', (tester) async {
    updates.offer = release();
    await open(tester);
    await tap(tester, 'Not now');
    expect(offer, findsNothing);
    expect(updates.installed, isEmpty);
  });

  for (final reason in [null, ...UpdateFailureReason.values]) {
    testWidgets('floats in the header beside its button, ${reason?.name}', (
      tester,
    ) async {
      await open(tester);
      final before = tester.getRect(find.text('Foreman').first);

      updates
        ..offer = release(build: 1234)
        ..failure = reason;
      await open(tester);
      if (reason != null) {
        await tester.tap(offer);
        await tester.pumpAndSettle();
        expect(find.textContaining('Try again'), findsOneWidget);
      }

      expect(tester.getRect(find.text('Foreman').first), before);
      final pill = tester.getRect(find.byType(NoticePill));
      final menu = tester.getRect(control(RegExp('^Menu')));
      expect(pill.left, greaterThan(menu.right));
      expect(pill.right, lessThan(phone.width));
      expect(pill.bottom, lessThanOrEqualTo(menu.bottom), reason: 'one line');
    });
  }

  testWidgets('leaves the menu all of its controls', (tester) async {
    updates.offer = release();
    await open(tester);
    await tap(tester, RegExp('^Menu'));
    expect(offer.hitTestable(), findsNothing);
    await tap(tester, RegExp('Settings'));
    expect(find.text('Settings'), findsWidgets);
    expect(offer.hitTestable(), findsOneWidget);
  });

  testWidgets('shows on a page without a header too', (tester) async {
    updates.offer = release();
    await openApp(tester, updates: updates, at: '/nowhere');
    expect(offer.hitTestable(), findsOneWidget);
    await tap(tester, 'Open the chat');
    expect(offer.hitTestable(), findsOneWidget);
  });

  testWidgets('"Later" hides this version, and a newer one still shows', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 22, 9);
    updates.offer = release();
    final controller = UpdateController(updates, now: () => now);
    addTearDown(controller.dispose);

    await controller.check();
    controller.later();
    expect(controller.state, isA<NoUpdate>());

    now = now.add(UpdateController.pause);
    await controller.check();
    expect(controller.state, isA<NoUpdate>());

    updates.offer = release(build: 8);
    now = now.add(UpdateController.pause);
    await controller.check();
    expect(controller.state, isA<UpdateReady>());
  });

  testWidgets('looks again when Didi comes back, at most every 15 minutes', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 22, 9);
    final controller = UpdateController(updates, now: () => now);
    addTearDown(controller.dispose);

    await controller.check();
    now = now.add(const Duration(minutes: 14));
    await controller.check();
    expect(updates.checks, 1);
    now = now.add(const Duration(minutes: 1));
    await controller.check();
    expect(updates.checks, 2);
  });

  testWidgets('coming back to the app looks for a new version', (tester) async {
    updates.noSignal = true;
    await open(tester);
    expect(updates.checks, 1);

    updates
      ..noSignal = false
      ..offer = release();
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    await tester.pump();
    expect(offer, findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('looks right and can be tapped, ${brightness.name}', (
      tester,
    ) async {
      final look = brightness.name;
      updates
        ..offer = release()
        ..download = Completer();
      await openApp(tester, updates: updates, brightness: brightness);
      await expectTappable(tester);
      await expectScreen(tester, 'update-ready-$look');

      await tester.tap(offer);
      await tester.pump();
      updates.progress(0.42);
      await tester.pumpAndSettle();
      await expectScreen(tester, 'update-downloading-$look');

      updates.download!.completeError(
        const UpdateFailure(UpdateFailureReason.download),
      );
      await tester.pumpAndSettle();
      await expectScreen(tester, 'update-failed-$look');
    });
  }

  testWidgets('long words wrap at a large text size', (tester) async {
    updates
      ..offer = release()
      ..sameSigner = false;
    await openApp(tester, updates: updates, textScale: 1.6);
    await expectTappable(tester);
    await expectScreen(tester, 'update-large-text');
  });
}
