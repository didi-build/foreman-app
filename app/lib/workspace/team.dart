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

/// The answer to "Is the team set up well?": in short, and why.
({String answer, String why}) teamVerdict(Team team) {
  final (passed: _, :sentBack, all: reviews) = reviewTotals(team);
  final personas = [
    for (final total in personaTotals(team))
      if (total.ended >= enoughRuns) total,
  ]..sort((a, b) => _share(a).compareTo(_share(b)));
  if (reviews < enoughReviews && personas.isEmpty) {
    return (
      answer: 'Too early to say',
      why: 'There are too few reviews and runs so far.',
    );
  }
  final back = reviews < enoughReviews ? 0.0 : sentBack / reviews;
  final weakest = personas.firstOrNull;
  final problems = [
    if (back >= 0.5)
      'most work comes back from Quality'
    else if (back >= _comingBackOften)
      'Quality sent back $sentBack of $reviews reviews',
    if (weakest != null && _share(weakest) < _finishingWell)
      '${weakest.ended - weakest.finished} of ${weakest.ended} '
          '${weakest.persona.displayName} runs ended without a result',
  ];
  if (problems.isEmpty) {
    return (
      answer: 'So far, yes',
      why: 'Little work comes back, and most runs finish.',
    );
  }
  final why = problems.join(', and ');
  return (
    answer: 'Not yet',
    why: '${why[0].toUpperCase()}${why.substring(1)}.',
  );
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
