import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';

// The sums and the wording behind the weekly model test (Foreman's ADR 0132, D-656).

/// Fewer answers than these say too little about a model.
const enoughAnswers = 6;

/// How much larger another model's share of right answers must be to call it better.
const _clearlyMore = 0.2;

/// How one model did, over one job or over several.
typedef ModelScore = ({String model, int correct, int total, double usd});

double shareRight(ModelScore score) => score.correct / score.total;

/// The newest week in which the open models were tested, or null before the first test.
TestWeek? latestTest(ModelTests tests) => tests.weeks
    .where((week) => week.results.any((result) => !result.isBaseline))
    .lastOrNull;

/// The scores of the open models in [week], the best first and the cheaper one first when equal.
List<ModelScore> modelScores(TestWeek week, {TestedJob? job}) => _added([
  for (final result in week.results)
    if (!result.isBaseline && (job == null || result.job == job)) result,
]);

/// Claude's score in [week], over all its models, or null in a week without it.
ModelScore? baselineScore(TestWeek week) {
  final all = week.results.where((result) => result.isBaseline);
  if (all.isEmpty) return null;
  return all
      .map(_scoreOf)
      .reduce(
        (sum, one) => (
          model: 'Claude',
          correct: sum.correct + one.correct,
          total: sum.total + one.total,
          usd: sum.usd + one.usd,
        ),
      );
}

ModelScore _scoreOf(ModelTestResult result) => (
  model: result.model,
  correct: result.correct,
  total: result.total,
  usd: result.usd,
);

List<ModelScore> _added(List<ModelTestResult> results) =>
    [
      for (final model in {for (final result in results) result.model})
        results
            .where((result) => result.model == model)
            .map(_scoreOf)
            .reduce(
              (sum, one) => (
                model: model,
                correct: sum.correct + one.correct,
                total: sum.total + one.total,
                usd: sum.usd + one.usd,
              ),
            ),
    ]..sort((a, b) {
      final byShare = shareRight(b).compareTo(shareRight(a));
      return byShare != 0 ? byShare : a.usd.compareTo(b.usd);
    });

/// Every open model that was tested, in an order that does not change with its results.
List<String> testedModels(ModelTests tests) => {
  for (final week in tests.weeks)
    for (final result in week.results)
      if (!result.isBaseline) result.model,
}.toList()..sort();

/// How the model that does a job now compares with the others in the newest test.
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

  /// Whether every other model got more right than the one in use.
  bool get _isWeakest =>
      scores.every((one) => one.model == inUse || _beatsUsed(one));

  bool _beatsUsed(ModelScore score) => shareRight(score) > shareRight(used!);
}

/// Each job of the newest test, in a fixed order.
List<JobVerdict> jobVerdicts(ModelTests tests) => switch (latestTest(tests)) {
  null => const [],
  final week => [
    for (final job in TestedJob.values)
      if (modelScores(week, job: job) case final scores when scores.isNotEmpty)
        JobVerdict(job, scores: scores, inUse: tests.inUse[job]),
  ],
};

/// The one thing to know from the newest test: the job whose model is beaten the most.
String modelTestSentence(ModelTests tests) {
  final verdicts = jobVerdicts(tests);
  if (verdicts.isEmpty) return 'The models have no test results yet.';
  final beaten = [
    for (final verdict in verdicts)
      if (verdict.better != null) verdict,
  ]..sort((a, b) => b._gap.compareTo(a._gap));
  if (beaten.isEmpty) {
    return verdicts.every(
          (verdict) => verdict.used == null || verdict.isTooEarly,
        )
        ? 'It is too early to say which model is best for which job.'
        : 'No other model does clearly better than the ones we use.';
  }
  final worst = beaten.first;
  final (:model, :correct, :total, usd: _) = worst.better!;
  final who = switch (worst.job) {
    TestedJob.reviews => ('Quality uses', 'for reviews'),
    TestedJob.plans => ('Product uses', 'for plans'),
    TestedJob.decisions => ('We use', 'to decide together'),
  };
  final what = worst._isWeakest ? 'the weakest model' : 'a weaker model';
  final other = correct == total
      ? 'got them all right'
      : 'got $correct of $total right';
  return '${who.$1} $what ${who.$2}. ${shortModelName(model)} $other.';
}

/// A model's name without its maker, version and date: "DeepSeek Flash" for
/// "deepseek-ai/DeepSeek-V4.1-Flash-1017".
String shortModelName(String model) {
  final full = modelName(model);
  final words = full
      .split('-')
      .where((word) => !RegExp(r'^[A-Za-z]?\d[\d.]*$').hasMatch(word));
  return words.isEmpty ? full : words.join(' ');
}
