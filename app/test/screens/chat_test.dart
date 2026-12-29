// Seam: the whole app on the sample client or on one the test drives (widget): the router, the
// pages and the client together, used the way Didi uses them.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/design/message_bubble.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:foreman_app/screens/message_log.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/sample/sample_data.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart' hide Step;

import '../support/hand_client.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

final _sample = createSampleWorkspace(DateTime.utc(2026, 12, 22, 15));

Workspace _mainChatWith(List<Message> messages) => _sample.copyWith(
  conversations: {..._sample.conversations, mainChat: Conversation(messages)},
);

final _longChat = _mainChatWith([
  for (var index = 0; index < 60; index++)
    PersonaMessage('m$index', Persona.values[index % 5], text: 'Note $index'),
]);

/// Opens the bar over the chat, the row of [title] in it, and its thread.
Future<void> talkAbout(WidgetTester tester, String title) async {
  await tap(tester, RegExp(r'^\d+ needs? you$'));
  await tap(tester, RegExp('^$title, needs you'));
  final toThread = find.textContaining(
    RegExp('Talk about it|Answer in the thread'),
  );
  await tester.ensureVisible(toThread.first);
  await tester.pumpAndSettle();
  await tester.tap(toThread.first);
  await tester.pumpAndSettle();
}

Future<void> openThreadFromMenu(WidgetTester tester, String title) async {
  await tap(tester, RegExp('^Menu'));
  await tap(tester, 'Open threads');
  await tap(tester, RegExp('^$title'));
  await tap(tester, 'Talk about it');
}

void main() {
  testWidgets('takes an idea from the main chat to a running build', (
    tester,
  ) async {
    await openApp(tester);
    await send(tester, 'Add a search page to form-trial');
    await talkAbout(tester, 'Add a search page to form-trial');
    await tap(tester, 'The smallest slice I can try');
    expect(
      find.textContaining('joined to look at the screen', findRichText: true),
      findsOneWidget,
    );
    await tap(tester, 'On its own screen');
    expect(find.text('Placement: on its own screen'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Build it'));
    await tester.pumpAndSettle();

    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Split into 2 items'), findsOneWidget);
    expect(find.text('Change'), findsNothing);
  });

  testWidgets("opens a card in place, down to a persona's note", (
    tester,
  ) async {
    await openApp(tester);
    await tap(tester, RegExp('^form-trial\nStep 3 of 6'));
    expect(find.text('Three short steps under the headline'), findsOneWidget);
    await tester.ensureVisible(find.text('Split into 2 items'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Split into 2 items'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Looking for the part', findRichText: true),
      findsWidgets,
    );
    expect(find.text('Foreman'), findsWidgets, reason: 'still the main chat');
  });

  testWidgets('a card that opens comes into view from its top', (tester) async {
    await openApp(tester);
    await tap(tester, RegExp('^form-trial\nStep 3 of 6'));
    final title = find.text('Add a How it works section').hitTestable();
    expect(title, findsWidgets);
  });

  testWidgets('keeps an unsent message while another thread is open, and '
      'after the app closes', (tester) async {
    final storage = MemoryStorage();
    await openApp(tester, storage: storage);
    await tester.enterText(find.byType(TextField), 'Half a thought');
    await openThreadFromMenu(tester, 'Dark theme');
    expect(messageBox(tester), isEmpty);
    await tap(tester, RegExp('^Back'));
    expect(messageBox(tester), 'Half a thought');

    await openApp(tester, storage: storage);
    expect(messageBox(tester), 'Half a thought');
    await tap(tester, 'Send');
    await openApp(tester, storage: storage);
    expect(messageBox(tester), isEmpty);
  });

  testWidgets("the phone's back button leaves a thread for the main chat", (
    tester,
  ) async {
    await openApp(tester);
    await openThreadFromMenu(tester, 'Dark theme');
    expect(control('Thread'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(control('Thread'), findsNothing);
    expect(control('Main chat'), findsOneWidget);
  });

  testWidgets('"Change" on a plan puts the cursor in the message box', (
    tester,
  ) async {
    final [work, ...others] = _sample.works;
    final client = HandClient(
      workspace: _sample.copyWith(
        works: [
          work.copyWith(
            stage: WorkStage.ready,
            steps: const [],
            need: () => const PlanApproval(),
          ),
          ...others,
        ],
      ),
    );
    await openApp(tester, client: client, at: '/thread/${work.id}');
    expect(tester.testTextInput.isVisible, isFalse);
    await tap(tester, 'Change');
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('a picked design no longer waits for Didi', (tester) async {
    await openApp(tester);
    expect(find.textContaining('1 waiting for you'), findsOneWidget);
    await tap(tester, 'Three in a row');
    expect(find.textContaining('waiting for you'), findsNothing);
    expect(control('One step at a time'), findsNothing);
  });

  testWidgets(
    'leaves out the card of work that is gone, and no face in its place',
    (tester) async {
      await openApp(
        tester,
        client: HandClient(
          workspace: _mainChatWith(const [
            PersonaMessage('1', Persona.product, text: 'Two things.'),
            PersonaMessage('2', Persona.product, card: WorkCardRef('gone')),
            PersonaMessage('3', Persona.product, card: WorkCardRef('gone-too')),
          ]),
        ),
      );
      final face = find.descendant(
        of: find.byType(MessageLog),
        matching: find.byType(PersonaAvatar),
      );
      expect(
        tester.getBottomLeft(face).dy,
        closeTo(tester.getBottomLeft(find.byType(PersonaBubble)).dy, 1),
      );
    },
  );

  testWidgets('answers what it cost with a card', (tester) async {
    await openApp(tester);
    await tester.ensureVisible(control('What did it cost?'));
    await tap(tester, 'What did it cost?');
    expect(control(RegExp(r'This week\n\$\d+\.\d\d')), findsOneWidget);
  });

  testWidgets('a real keyboard sends with Enter, not with Shift and Enter', (
    tester,
  ) async {
    final client = HandClient(workspace: _sample);
    await openApp(tester, client: client);
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(client.commands, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(client.commands, ['send main: Hello']);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets("the phone's keyboard sends with its send key and stays open", (
    tester,
  ) async {
    final client = HandClient(workspace: _sample);
    await openApp(tester, client: client);
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(client.commands, ['send main: Hello']);
    expect(messageBox(tester), isEmpty);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('says so when a message does not go through, and gives it back', (
    tester,
  ) async {
    final client = HandClient(workspace: _sample, refuses: true);
    await openApp(tester, client: client);
    await send(tester, 'Hello');
    expect(find.textContaining('Try again'), findsOneWidget);
    expect(messageBox(tester), 'Hello');

    client.refuses = false;
    await tap(tester, 'Send');
    expect(find.textContaining('Try again'), findsNothing);
  });

  testWidgets('a new message comes into view while Didi reads older ones', (
    tester,
  ) async {
    final client = HandClient(workspace: _longChat);
    await openApp(tester, client: client);
    expect(find.text('Note 59').hitTestable(), findsOneWidget);
    await tester.drag(find.text('Note 57'), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Note 59').hitTestable(), findsNothing);

    client.say(
      _mainChatWith([
        ..._longChat.conversations[mainChat]!.messages,
        const PersonaMessage('new', Persona.foreman, text: 'Just now'),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Just now').hitTestable(), findsOneWidget);
  });

  testWidgets('a request of real work is answered outside the app', (
    tester,
  ) async {
    const page = 'https://windmill.example/answer';
    final opened = <Uri>[];
    final realWork = Workspace(
      today: _sample.today,
      projects: _sample.projects,
      works: [
        _sample.works.first.copyWith(
          need: () => const OpenRequests([
            Request(
              id: 'r1',
              persona: Persona.designer,
              question: 'Pick a layout for the card',
            ),
          ], answerPage: page),
        ),
      ],
      conversations: _sample.conversations,
      settings: _sample.settings,
      pausedProjectIds: const {},
      costs: const [],
      reports: const [],
      log: const [],
    );
    await openApp(
      tester,
      client: HandClient(workspace: realWork),
      openPage: (page) async => opened.add(page),
    );
    expect(find.text('Pick a layout for the card'), findsOneWidget);
    await tap(tester, 'Answer in Windmill');
    expect(opened, [Uri.parse(page)]);
  });

  testWidgets('says that it is opening, and when Foreman does not answer', (
    tester,
  ) async {
    final client = HandClient();
    await openApp(tester, client: client);
    expect(find.text('Opening your projects'), findsOneWidget);
    client.trouble(Trouble.unreachable);
    await tester.pumpAndSettle();
    expect(find.text('Foreman does not answer'), findsOneWidget);
    client.say(_sample);
    await tester.pumpAndSettle();
    expect(control('Main chat'), findsOneWidget);
  });

  testWidgets('says so when a thread or a page does not exist', (tester) async {
    for (final link in ['/thread/gone', '/nowhere']) {
      await openApp(tester, at: link);
      expect(find.text('There is nothing here'), findsOneWidget);
      await tap(tester, 'Open the chat');
      expect(control('Main chat'), findsOneWidget);
    }
  });

  testWidgets('everything Didi can tap is big enough and has a label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final link in ['/', '/thread/how-it-works']) {
      await openApp(tester, at: link);
      await expectTappable(tester);
    }
    semantics.dispose();
  });

  for (final brightness in Brightness.values) {
    final look = brightness.name;
    testWidgets('looks right in $look', (tester) async {
      await openApp(tester, brightness: brightness);
      await expectScreen(tester, 'chat-main-$look');
      await tap(tester, '1 needs you');
      await tap(tester, RegExp('^Add a How it works section, needs you'));
      await expectScreen(tester, 'chat-needs-open-$look');
      await openApp(tester, brightness: brightness);
      await tester.ensureVisible(control('What did it cost?'));
      await tap(tester, 'What did it cost?');
      await expectScreen(tester, 'chat-cost-$look');
      await talkAbout(tester, 'Add a How it works section');
      await expectScreen(tester, 'chat-thread-$look');
    });

    testWidgets('looks right while an idea is shaped, in $look', (
      tester,
    ) async {
      await openApp(tester, brightness: brightness);
      await send(tester, 'Add a search page to form-trial');
      await talkAbout(tester, 'Add a search page to form-trial');
      await expectScreen(tester, 'chat-question-$look');
      await tap(tester, 'The smallest slice I can try');
      await tap(tester, 'On its own screen');
      await expectScreen(tester, 'chat-plan-$look');
    });
  }

  testWidgets('fits a phone with very large text', (tester) async {
    await openApp(tester, textScale: 2);
    await expectScreen(tester, 'chat-large-text');
  });
}
