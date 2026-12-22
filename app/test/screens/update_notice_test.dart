// Seam: the update notice in the running app, with the updates replaced (widget).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/app.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:foreman_app/platform/updates/update_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_updates.dart';

void main() {
  late FakeUpdates updates;

  setUp(() => updates = FakeUpdates());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(ForemanApp(updates: updates));
    await tester.pump();
  }

  testWidgets('shows nothing when this is the newest version', (tester) async {
    await open(tester);
    expect(updates.checks, 1);
    expect(find.text('Update'), findsNothing);
  });

  testWidgets('shows nothing with no signal, and never on the web', (
    tester,
  ) async {
    updates.noSignal = true;
    await open(tester);
    expect(find.text('Update'), findsNothing);

    await tester.pumpWidget(const ForemanApp(key: Key('web')));
    await tester.pump();
    expect(find.text('Update'), findsNothing);
  });

  testWidgets(
    'offers a newer version, downloads it when asked and hands it to Android',
    (tester) async {
      updates
        ..offer = release()
        ..download = Completer();
      await open(tester);
      expect(find.text('Version 0.1.7 is ready'), findsOneWidget);
      expect(find.text('16 MB to download'), findsOneWidget);
      expect(updates.installed, isEmpty, reason: 'nothing downloads by itself');

      await tester.tap(find.text('Update'));
      await tester.pump();
      updates.progress(0.42);
      await tester.pump();
      expect(find.text('Downloading version 0.1.7'), findsOneWidget);
      expect(find.text('42%'), findsOneWidget);

      updates.download!.complete();
      await tester.pump();
      expect(updates.installed, [7]);
      // Didi may close Android's install screen, so the offer stays.
      expect(find.text('Update'), findsOneWidget);
    },
  );

  testWidgets('says what went wrong and offers another try', (tester) async {
    updates
      ..offer = release()
      ..download = Completer();
    await open(tester);
    await tester.tap(find.text('Update'));
    await tester.pump();
    updates.download!.completeError(
      const UpdateFailure(UpdateFailureReason.download),
    );
    await tester.pump();
    expect(find.textContaining('did not finish'), findsOneWidget);

    updates.download = null;
    await tester.tap(find.text('Try again'));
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
    expect(find.textContaining('remove the app you have'), findsOneWidget);
    await tester.tap(find.text('Download it'));
    await tester.pump();
    expect(updates.openedInBrowser, [7]);
    expect(updates.installed, isEmpty);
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
    expect(find.text('Update'), findsOneWidget);
  });
}
