import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';

// The answers to the three questions that are always there. They need no model: each is read from
// the workspace, so the sample and the live client answer them the same way.

enum _StandingQuestion { needsMe, cost, running }

final _needsMe = RegExp(
  r'\b(needs?|waiting)\b.*\b(me|my)\b',
  caseSensitive: false,
);
final _cost = RegExp(r'\b(costs?|spent|spend|money)\b', caseSensitive: false);
final _running = RegExp(
  r'\b(running|building|going|status|progress)\b',
  caseSensitive: false,
);

/// The question about everything that a message asks, if it does.
_StandingQuestion? _questionIn(String text) {
  if (_needsMe.hasMatch(text)) return _StandingQuestion.needsMe;
  if (!text.endsWith('?')) return null;
  if (_cost.hasMatch(text)) return _StandingQuestion.cost;
  return _running.hasMatch(text) ? _StandingQuestion.running : null;
}

class StandingReply {
  const StandingReply(this.text, [this.cards = const []]);

  final String text;
  final List<ChatCard> cards;
}

String _countOf(
  int count, {
  required String none,
  required String one,
  required String many,
}) => switch (count) {
  0 => none,
  1 => one,
  _ => '$count $many',
};

List<ChatCard> _cardsOf(Iterable<Work> works) => [
  for (final work in works) WorkCardRef(work.id),
];

/// The answer when [text] is a question about everything, or null when it is not.
StandingReply? standingReply(Workspace workspace, String text) =>
    switch (_questionIn(text)) {
      null => null,
      _StandingQuestion.cost =>
        workspace.readOnly
            ? const StandingReply(
                'I cannot show costs here yet. They come next.',
              )
            : const StandingReply('Here is what each project used.', [
                CostCardRef(),
              ]),
      _StandingQuestion.needsMe => _needsReply(needingDidi(workspace)),
      _StandingQuestion.running => _runningReply(
        beingBuilt(workspace),
        waitingForNextStep(workspace),
      ),
    };

StandingReply _needsReply(List<Work> works) => StandingReply(
  _countOf(
    works.length,
    none: 'Nothing needs you right now.',
    one: 'One thing needs you.',
    many: 'things need you.',
  ),
  _cardsOf(works),
);

StandingReply _runningReply(List<Work> running, List<Work> waiting) {
  final progress = _countOf(
    running.length,
    none: 'Nothing is building right now.',
    one: 'One build is moving along.',
    many: 'builds are moving along.',
  );
  final idle = _countOf(
    waiting.length,
    none: '',
    one: 'One build waits for its next step.',
    many: 'builds wait for their next step.',
  );
  return StandingReply(
    '$progress $idle'.trim(),
    _cardsOf(running.followedBy(waiting)),
  );
}
