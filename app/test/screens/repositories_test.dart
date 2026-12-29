// Seam: a project and its repository archived together, in the whole app (widget), with the phone's
// key and GitHub replaced.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/platform/github/android_signing_key.dart';
import 'package:foreman_app/workspace/archiver.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/sample/sample_client.dart';
import 'package:material_ui/material_ui.dart';

import '../support/hand_archiver.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

const _repository = 'didi-build/form-trial';

void main() {
  late HandArchiver archiver;
  late SampleClient client;

  setUp(() {
    archiver = HandArchiver();
    client = stillSample();
  });

  Future<void> open(
    WidgetTester tester,
    String at, {
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) => openApp(
    tester,
    at: at,
    client: client,
    archiver: archiver,
    brightness: brightness,
    textScale: textScale,
  );

  Future<void> archive(WidgetTester tester) async {
    await open(tester, '/settings/project/form-trial');
    await scrollTo(tester, find.text('Archive this project'));
    await tap(tester, 'Archive this project');
  }

  testWidgets('archives the repository too, and Undo restores both', (
    tester,
  ) async {
    await archive(tester);
    expect(archiver.archivedOnes, {_repository});
    expect(find.text('form-trial archived'), findsOneWidget);
    await tap(tester, 'Undo');
    expect(archiver.archivedOnes, isEmpty);
    expect(find.text('Archived today'), findsNothing);
  });

  testWidgets('says so when Didi backs out, and can do it later', (
    tester,
  ) async {
    archiver.backsOut = true;
    await archive(tester);
    expect(
      find.text('form-trial archived. Its repository is still open'),
      findsOneWidget,
    );
    archiver.backsOut = false;
    await scrollTo(tester, find.text('Still open on GitHub'));
    await tap(tester, 'Archive Repository of form-trial');
    expect(archiver.archivedOnes, {_repository});
    expect(find.text('Still open on GitHub'), findsNothing);
  });

  testWidgets('leaves the project archived when Didi backs out of restoring', (
    tester,
  ) async {
    await client.archiveProject('form-trial', archived: true);
    archiver
      ..archivedOnes.add(_repository)
      ..backsOut = true;
    await open(tester, '/settings');
    await scrollTo(tester, find.text('Archived today'));
    await tap(tester, 'Restore form-trial');
    expect(find.text('Archived today'), findsOneWidget);
  });

  testWidgets('a phone with no key leads to setting it up', (tester) async {
    archiver.hasKey = false;
    await client.archiveProject('form-trial', archived: true);
    await open(tester, '/settings');
    await scrollTo(tester, find.text('Still open on GitHub'));
    await tap(tester, 'Archive Repository of form-trial');
    expect(find.text('Choose the key file'), findsOneWidget);
  });

  testWidgets('a browser only says what is open, and does not restore over an '
      'archived repository', (tester) async {
    archiver = HandArchiver(isPhone: false, hasKey: false);
    await client.archiveProject('form-trial', archived: true);
    await open(tester, '/settings');
    expect(find.text('Repositories on GitHub'), findsNothing);
    await scrollTo(
      tester,
      find.text('Still open on GitHub. Your phone can archive it'),
    );
    archiver.archivedOnes.add(_repository);
    await tap(tester, 'Restore form-trial');
    expect(find.textContaining('in the Android app'), findsOneWidget);
    expect(find.text('Archived today'), findsOneWidget);

    await open(tester, '/settings/repositories');
    expect(find.text('There is nothing here'), findsOneWidget);
  });

  testWidgets("leaves Foreman's own repositories alone", (tester) async {
    await open(tester, '/settings/project/launchpad');
    await scrollTo(tester, find.text('Archive this project'));
    expect(find.textContaining('its repository on GitHub'), findsNothing);
    await tap(tester, 'Archive this project');
    expect(archiver.archivedOnes, isEmpty);
    expect(find.text('launchpad archived'), findsOneWidget);
  });

  testWidgets('takes the key, says what is left to do, and can remove it', (
    tester,
  ) async {
    archiver
      ..hasKey = false
      ..setup = Setup.fileLeft
      ..refuses = const Problem('GitHub did not accept this key.');
    await open(tester, '/settings/repositories');
    await tester.enterText(find.byType(TextField), 'id 42');
    await tester.pump();
    await tap(tester, 'Choose the key file');
    expect(find.text('GitHub did not accept this key.'), findsOneWidget);

    archiver.refuses = null;
    await tap(tester, 'Choose the key file');
    expect(find.text('Has the key'), findsOneWidget);
    expect(find.textContaining('delete the key file'), findsOneWidget);
    await tap(tester, 'Remove Has the key');
    expect(find.text('Choose the key file'), findsOneWidget);
  });

  testWidgets('what the phone refuses comes in words for Didi', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      AndroidSigningKey.channel,
      (call) async => throw PlatformException(code: 'not_a_key'),
    );
    await expectLater(
      const AndroidSigningKey().choose(),
      throwsA(isA<Problem>()),
    );
  });

  for (final brightness in Brightness.values) {
    final look = brightness.name;
    testWidgets('looks right in $look', (tester) async {
      await client.archiveProject('form-trial', archived: true);
      await open(tester, '/settings', brightness: brightness);
      await scrollTo(tester, find.text('Still open on GitHub'));
      await expectScreen(tester, 'settings-repository-open-$look');
      await open(tester, '/settings/repositories', brightness: brightness);
      await expectScreen(tester, 'repositories-ready-$look');
      archiver.hasKey = false;
      await open(tester, '/settings/repositories', brightness: brightness);
      await expectScreen(tester, 'repositories-$look');
    });
  }

  testWidgets('fits very large text, and everything can be tapped', (
    tester,
  ) async {
    archiver.hasKey = false;
    final semantics = tester.ensureSemantics();
    await open(tester, '/settings/repositories');
    await expectTappable(tester);
    semantics.dispose();
    await open(tester, '/settings/repositories', textScale: 2);
    await expectScreen(tester, 'repositories-large-text');
  });
}
