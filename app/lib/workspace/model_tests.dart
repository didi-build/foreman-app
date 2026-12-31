import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';

// The sums and the wording behind the weekly model test (Foreman's ADR 0132, D-656,
// and ADR 0141). A model is compared by what one right answer costs, with its wrong tries paid for.

/// Fewer answers than these say too little about a model.
const enoughAnswers = 6;

/// How much larger another model's share of right answers must be to call it better.
const _clearlyMore = 0.2;

/// The most that a model's right answers may cost, next to the one in use, to call it cheaper.
const _clearlyLess = 0.5;

/// How one model did at one job in the week of [week].
typedef ModelScore = ({
  String model,
  String week,
  int correct,
  int total,
  double usd,
});

double shareRight(ModelScore score) => score.correct / score.total;

/// What one right answer cost, with the wrong tries paid for, or null when none was right.
double? usdPerRight(ModelScore score) =>
    score.correct == 0 ? null : score.usd / score.correct;

/// A small amount as Didi reads it: "$1.20", "12¢", "2.5¢" or "0.09¢".
String formatSmallUsd(double usd) {
  final cents = usd * 100;
  if (cents >= 99.5) return formatUsd(usd);
  if (cents > 0 && cents < 0.01) return 'under 0.01¢';
  return '${cents.toStringAsFixed(cents >= 9.95
      ? 0
      : cents >= 0.995
      ? 1
      : 2)}¢';
}

/// The scores of the open models at [job] in [week], the best first and the cheaper one first when
/// equal.
List<ModelScore> weekScores(TestWeek week, TestedJob job) => _ranked([
  for (final result in week.results)
    if (!result.isBaseline && result.job == job) _scoreOf(result, week),
]);

/// Each open model's newest score at [job]. The dearer models are tested once a month, so the
/// scores can be of different weeks.
List<ModelScore> newestScores(ModelTests tests, TestedJob job) {
  final newest = <String, ModelScore>{
    for (final week in tests.weeks)
      for (final score in weekScores(week, job)) score.model: score,
  };
  return _ranked(newest.values.toList());
}

/// Claude's score at [job] in [week], or null in a week without it.
ModelScore? baselineScore(TestWeek week, TestedJob job) => week.results
    .where((result) => result.isBaseline && result.job == job)
    .map((result) => _scoreOf(result, week, model: 'Claude'))
    .firstOrNull;

ModelScore _scoreOf(ModelTestResult result, TestWeek week, {String? model}) => (
  model: model ?? result.model,
  week: week.week,
  correct: result.correct,
  total: result.total,
  usd: result.usd,
);

List<ModelScore> _ranked(List<ModelScore> scores) => scores
  ..sort((a, b) {
    final byShare = shareRight(b).compareTo(shareRight(a));
    return byShare != 0 ? byShare : a.usd.compareTo(b.usd);
  });

/// The scores with a right answer, the lowest price of one first, and then those without.
List<ModelScore> byPrice(List<ModelScore> scores) => [...scores]
  ..sort(
    (a, b) => (usdPerRight(a) ?? double.infinity).compareTo(
      usdPerRight(b) ?? double.infinity,
    ),
  );

/// How the model that does a job now compares with the others in their newest tests.
class JobVerdict {
  JobVerdict(this.job, {required this.scores, required this.inUse});

  final TestedJob job;

  /// The best first.
  final List<ModelScore> scores;

  /// The model that does the job now, or null when that is not known.
  final String? inUse;

  /// The score of the model in use, or null when it was not tested.
  ModelScore? get used =>
      scores.where((score) => score.model == inUse).firstOrNull;

  /// The newest week that tested a model at the job.
  String get week => scores
      .map((score) => score.week)
      .reduce((a, b) => a.compareTo(b) > 0 ? a : b);

  /// Whether the model in use has too few answers for a comparison.
  bool get isTooEarly => used != null && used!.total < enoughAnswers;

  /// By how much the best model beats the one in use, as a share of the answers.
  double get _gap =>
      used == null ? 0 : shareRight(scores.first) - shareRight(used!);

  /// Whether no tested model got a larger share right than the one in use.
  bool get isBest => used != null && _gap <= 0;

  /// The model that did clearly better than the one in use, if there is one.
  ModelScore? get better =>
      !isTooEarly && _gap >= _clearlyMore && scores.first.total >= enoughAnswers
      ? scores.first
      : null;

  /// The model that did at least as well for a clearly lower price, if none did clearly better.
  ModelScore? get cheaper {
    final own = used == null ? null : usdPerRight(used!);
    if (own == null || isTooEarly || better != null) return null;
    return byPrice(scores)
        .where(
          (score) =>
              score.total >= enoughAnswers &&
              shareRight(score) >= shareRight(used!) &&
              usdPerRight(score)! <= own * _clearlyLess,
        )
        .firstOrNull;
  }

  /// How much less a right answer of [cheaper] costs, as a share of today's price.
  double get saving => switch (cheaper) {
    null => 0,
    final other => 1 - usdPerRight(other)! / usdPerRight(used!)!,
  };

  /// Whether every other model got more right than the one in use.
  bool get _isWeakest =>
      scores.every((one) => one.model == inUse || _beatsUsed(one));

  bool _beatsUsed(ModelScore score) => shareRight(score) > shareRight(used!);
}

/// Each tested job. First those with a clearly better model, then those with a cheaper one that is
/// as good, and then the others, in a fixed order.
List<JobVerdict> jobVerdicts(ModelTests tests) {
  final all = [
    for (final job in TestedJob.values)
      if (newestScores(tests, job) case final scores when scores.isNotEmpty)
        JobVerdict(job, scores: scores, inUse: tests.inUse[job]),
  ];
  return [
    ...all.where((one) => one.better != null).toList()
      ..sort((a, b) => b._gap.compareTo(a._gap)),
    ...all.where((one) => one.cheaper != null).toList()
      ..sort((a, b) => b.saving.compareTo(a.saving)),
    ...all.where((one) => one.better == null && one.cheaper == null),
  ];
}

/// "59%", and never "100%" for something that still costs a little.
String formatSaving(double share) => '${(share * 100).floor().clamp(0, 99)}%';

/// The one thing to know from the newest tests: the job whose model is beaten the most, or else
/// the one that could cost the least.
String modelTestSentence(ModelTests tests) {
  final verdicts = jobVerdicts(tests);
  if (verdicts.isEmpty) return 'The models have no test results yet.';
  final first = verdicts.first;
  final (who, forWhat) = switch (first.job) {
    TestedJob.reviews => ('Quality uses', 'for reviews'),
    TestedJob.plans => ('Product uses', 'for plans'),
    TestedJob.decisions => ('We use', 'for deciding together'),
    TestedJob.chat => ('We use', 'for the chat'),
    TestedJob.code => ('The Developer uses', 'for code'),
    TestedJob.servers => ('Platform uses', 'for servers'),
    TestedJob.designs => ('The Designer uses', 'for designs'),
  };
  if (first.better case (
    :final model,
    :final correct,
    :final total,
    week: _,
    usd: _,
  )) {
    final what = first._isWeakest ? 'the weakest model' : 'a weaker model';
    final other = correct == total
        ? 'got them all right'
        : 'got $correct of $total right';
    return '$who $what $forWhat. ${shortModelName(model)} $other.';
  }
  if (first.cheaper case final other?) {
    return '${shortModelName(other.model)} is as good $forWhat as '
        '${shortModelName(first.inUse!)}, and costs '
        '${formatSaving(first.saving)} less.';
  }
  return verdicts.every((verdict) => verdict.used == null || verdict.isTooEarly)
      ? 'It is too early to say which model is best for which job.'
      : 'No other model does clearly better than the ones we use.';
}

/// A model's name without its maker, version and date: "DeepSeek Flash" for
/// "deepseek-ai/DeepSeek-V4.1-Flash-1017".
String shortModelName(String model) {
  final full = modelName(model);
  final words = full
      .split('-')
      .where(
        (word) =>
            !RegExp(r'^[A-Za-z]?\d[\d.]*B?$').hasMatch(word) &&
            !const {'Instruct', 'Turbo'}.contains(word),
      );
  return words.isEmpty ? full : words.join(' ');
}
