// Seam: what the app keeps of the conversations between two answers of the service (unit).
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/live/chat_history.dart';
import 'package:foreman_app/workspace/live/live_workspace.dart';
import 'package:foreman_app/workspace/live/message_id.dart';
import 'package:foreman_app/workspace/types.dart';

import '../support/fake_service.dart';

void main() {
  final example = readServiceAnswer(serviceExample);

  Workspace withMain(List<int> numbers, {bool hasOlder = true}) =>
      example.copyWith(
        conversations: {
          mainChat: Conversation([
            for (final number in numbers) DidiMessage('$number', '$number'),
          ], hasOlder: hasOlder),
        },
      );

  Conversation mainOf(ChatHistory history, Workspace sent) =>
      history.addTo(sent).conversations[mainChat]!;

  List<String> ids(Conversation conversation) => [
    for (final message in conversation.messages) message.id,
  ];

  test('keeps what slid out of the newest messages', () {
    final history = ChatHistory()..take(withMain([3, 4]));
    final next = withMain([4, 5]);
    history.take(next);
    expect(ids(mainOf(history, next)), ['3', '4', '5']);
  });

  test('starts over when messages in between are missing', () {
    final history = ChatHistory()..take(withMain([1, 2]));
    final next = withMain([8, 9]);
    history.take(next);
    final shown = mainOf(history, next);
    expect(ids(shown), ['8', '9']);
    expect(shown.hasOlder, isTrue);
  });

  test('a failed answer goes when a real one takes its place', () {
    final failed = example.copyWith(
      conversations: {
        mainChat: const Conversation([
          DidiMessage('1', 'Hello'),
          FailedMessage('2', AnswerFailure.unreachable),
        ]),
      },
    );
    final history = ChatHistory()..take(failed);
    final next = withMain([1, 3], hasOlder: false);
    history.take(next);
    expect(ids(mainOf(history, next)), ['1', '3']);
  });

  test('puts a plan first while it is talked through, and last once ready', () {
    Conversation threadOf(WorkStage stage) {
      final sent = example.copyWith(
        works: [
          for (final work in example.works)
            if (work.id == 'thread-1') work.copyWith(stage: stage),
        ],
      );
      final history = ChatHistory()..take(sent);
      return history.addTo(sent).conversations['thread-1']!;
    }

    expect(threadOf(WorkStage.planning).messages.first.id, 'card-thread-1');
    expect(threadOf(WorkStage.ready).messages.last.id, 'card-thread-1');
  });

  test('names each message with its own version 4 UUID', () {
    final made = {for (var count = 0; count < 100; count++) newMessageId()};
    expect(made, hasLength(100));
    expect(
      made,
      everyElement(
        matches(
          RegExp(
            '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\$',
          ),
        ),
      ),
    );
  });
}
