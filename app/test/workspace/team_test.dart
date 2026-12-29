// Seam: the answer and the wording of Team Insights (unit).
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/team.dart';
import 'package:foreman_app/workspace/types.dart';

Team _team({
  int passed = 0,
  int sentBack = 0,
  List<(int, int)> runs = const [],
}) => Team(
  reviews: [
    WeekReviews(week: '2026-12-20', passed: passed, sentBack: sentBack),
  ],
  runs: [
    for (final (index, (finished, ended)) in runs.indexed)
      PersonaRuns(
        persona: Persona.values[index + 1],
        model: 'maker/model',
        finished: finished,
        ended: ended,
        usd: 1,
      ),
  ],
  modelTest: const [],
);

void main() {
  test('gives no answer from a few reviews and runs', () {
    final verdict = teamVerdict(_team(sentBack: 9, runs: [(0, 19)]));
    expect(verdict.sentence, 'It is too early to say how the team does.');
  });

  test('says yes when little comes back and most runs finish', () {
    final verdict = teamVerdict(
      _team(passed: 8, sentBack: 2, runs: [(15, 20)]),
    );
    expect(
      verdict.sentence,
      'I sent back 1 in 5 reviews. The team is set up well so far.',
    );
  });

  test('names what comes back and the persona that finishes least', () {
    final verdict = teamVerdict(
      _team(passed: 17, sentBack: 30, runs: [(14, 20), (63, 107)]),
    );
    expect(
      verdict.sentence,
      'I sent back 30 of 47 reviews. The team is not set up well yet.',
    );
    expect(
      verdict.why,
      '30 of 47 reviews came back, and 44 of 107 Designer runs ended '
      'without a result.',
    );
  });

  test('leaves out a persona with too few runs', () {
    final verdict = teamVerdict(_team(passed: 10, runs: [(1, 19)]));
    expect(
      verdict.sentence,
      'I sent back none of 10 reviews. The team is set up well so far.',
    );
  });

  test('leaves out reviews when there are too few', () {
    final verdict = teamVerdict(_team(sentBack: 9, runs: [(10, 20)]));
    expect(verdict.sentence, 'The team is not set up well yet.');
    expect(verdict.why, '10 of 20 Product runs ended without a result.');
  });

  test('says how long something waited in its largest unit', () {
    expect(waitLabel(const Duration(days: 18, hours: 10)), '18 days');
    expect(waitLabel(const Duration(hours: 1, minutes: 50)), '1 hour');
    expect(waitLabel(const Duration(minutes: 20)), '20 minutes');
  });

  test('starts a week on Sunday', () {
    expect(weeksEnding('2026-12-27', 2), ['2026-12-20', '2026-12-27']);
    expect(weeksEnding('2026-12-26', 1), ['2026-12-20']);
  });
}
