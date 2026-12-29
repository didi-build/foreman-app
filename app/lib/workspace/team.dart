import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';

// The sums and the wording behind Team Insights (Foreman's ADR 0132, D-617).

/// Fewer reviews or runs than these say too little about the team.
const enoughReviews = 10;
const enoughRuns = 20;

/// The share of a persona's runs that must finish, and of reviews that may come back.
const _finishingWell = 0.75;
const _comingBackOften = 0.25;

typedef ReviewTotals = ({int passed, int sentBack, int all});

ReviewTotals reviewTotals(Team team) {
  final passed = team.reviews.fold(0, (sum, week) => sum + week.passed);
  final sentBack = team.reviews.fold(0, (sum, week) => sum + week.sentBack);
  return (passed: passed, sentBack: sentBack, all: passed + sentBack);
}

typedef PersonaTotal = ({
  Persona persona,
  int finished,
  int ended,
  double usd,
  List<PersonaRuns> models,
});

/// Each persona that ran, with its models, the one with most runs first.
List<PersonaTotal> personaTotals(Team team) => [
  for (final persona in Persona.values)
    if (team.runs.where((runs) => runs.persona == persona).toList()
        case final models when models.isNotEmpty)
      (
        persona: persona,
        finished: models.fold(0, (sum, runs) => sum + runs.finished),
        ended: models.fold(0, (sum, runs) => sum + runs.ended),
        usd: models.fold(0, (sum, runs) => sum + runs.usd),
        models: models..sort((a, b) => b.ended.compareTo(a.ended)),
      ),
];

/// Whether the team is set up well, in Quality's words, and why.
({String sentence, String why}) teamVerdict(Team team) {
  final (passed: _, :sentBack, all: reviews) = reviewTotals(team);
  final hasReviews = reviews >= enoughReviews;
  final personas = [
    for (final total in personaTotals(team))
      if (total.ended >= enoughRuns) total,
  ]..sort((a, b) => _share(a).compareTo(_share(b)));
  if (!hasReviews && personas.isEmpty) {
    return (
      sentence: 'It is too early to say how the team does.',
      why: 'There are too few reviews and runs so far.',
    );
  }
  final weakest = personas.firstOrNull;
  final comesBack = hasReviews && sentBack / reviews >= _comingBackOften;
  final endsEarly = weakest != null && _share(weakest) < _finishingWell;
  final reasons = [
    if (comesBack) '$sentBack of $reviews reviews came back',
    if (endsEarly)
      '${weakest.ended - weakest.finished} of ${weakest.ended} '
          '${weakest.persona.displayName} runs ended without a result',
  ];
  return (
    sentence: [
      if (hasReviews) 'I sent back ${_partOf(sentBack, reviews)} reviews.',
      reasons.isEmpty
          ? 'The team is set up well so far.'
          : 'The team is not set up well yet.',
    ].join(' '),
    why: reasons.isEmpty
        ? 'Little work comes back, and most runs finish.'
        : '${reasons.join(', and ')}.',
  );
}

/// "1 in 3" when that is close enough, or else "20 of 47".
String _partOf(int part, int all) {
  if (part == 0) return 'none of $all';
  final every = (all / part).round();
  return every > 1 && (part / all - 1 / every).abs() < 0.02
      ? '1 in $every'
      : '$part of $all';
}

double _share(PersonaTotal total) => total.finished / total.ended;

/// How long something waited: "18 days", "5 hours" or "20 minutes".
String waitLabel(Duration wait) {
  final (count, unit) = switch (wait) {
    Duration(:final inDays) when inDays > 0 => (inDays, 'day'),
    Duration(:final inHours) when inHours > 0 => (inHours, 'hour'),
    _ => (wait.inMinutes, 'minute'),
  };
  return '$count $unit${count == 1 ? '' : 's'}';
}
