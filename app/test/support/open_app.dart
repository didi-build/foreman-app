import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/app.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:foreman_app/workspace/archiver.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:foreman_app/workspace/sample/sample_client.dart';
import 'package:material_ui/material_ui.dart';

import 'screen_images.dart';

/// The sample with no waiting: personas answer at once and builds keep still.
SampleClient stillSample() => SampleClient(
  pace: const SamplePace(typing: Duration.zero, task: null),
  now: () => DateTime.utc(2026, 12, 22, 15),
);

/// The whole app as Didi opens it, on the sample client unless a test gives another.
Future<void> openApp(
  WidgetTester tester, {
  String? at,
  ForemanClient? client,
  Account? account,
  PhoneStorage? storage,
  AppUpdates? updates,
  Archiver? archiver,
  Future<void> Function(Uri)? openPage,
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) async {
  usePhone(tester, brightness: brightness, textScale: textScale);
  await tester.pumpWidget(
    ForemanApp(
      key: UniqueKey(),
      startsAt: at,
      client: client ?? stillSample(),
      account: account,
      storage: storage ?? MemoryStorage(),
      openPage: openPage ?? (_) async {},
      closedFrame: StillFrame.new,
      updates: updates,
      archiver: archiver,
    ),
  );
  await tester.pumpAndSettle();
}

/// In place of the web view, which tests do not have. It says what the page would be told.
class StillFrame extends StatelessWidget {
  const StillFrame(this.page, this.shown, this.onBroken, {super.key});

  final String page;
  final Map<String, String> shown;
  final VoidCallback onBroken;

  @override
  Widget build(BuildContext context) =>
      Center(child: Text('$page\n$shown', textAlign: TextAlign.center));
}

/// Finds a control by all that a screen reader says for it.
Finder control(Pattern label) => find.bySemanticsLabel(label);

Future<void> tap(WidgetTester tester, Pattern label) async {
  final found = control(label).hitTestable();
  await tester.tap(found);
  await tester.pumpAndSettle();
}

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

Future<void> send(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).hitTestable(), text);
  await tester.pump();
  await tap(tester, 'Send');
}

String messageBox(WidgetTester tester) => tester
    .widget<TextField>(find.byType(TextField).hitTestable())
    .controller!
    .text;
