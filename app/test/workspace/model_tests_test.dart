// Seam: what the weekly model test card says from its results (unit).
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/model_tests.dart';
import 'package:foreman_app/workspace/types.dart';

ModelTestResult _result(
  String model,
  int correct,
  int total, {
  TestedJob job = TestedJob.reviews,
  double usd = 1,
  bool isBaseline = false,
}) => ModelTestResult(
  job: job,
  model: model,
  correct: correct,
  total: total,
  usd: usd,
  isBaseline: isBaseline,
);

ModelTests _tests(
  List<ModelTestResult> results, {
  Map<TestedJob, String> inUse = const {
    TestedJob.reviews: 'maker/Used-V1',
    TestedJob.plans: 'maker/Used-V1',
  },
}) => ModelTests(
  weeks: [TestWeek(week: '2026-12-20', results: results)],
  inUse: inUse,
);

void main() {
  test('names the job whose model is beaten the most', () {
    expect(
      modelTestSentence(
        _tests([
          _result('maker/Used-V1', 7, 14),
          _result('maker/Other-V2', 14, 14),
          _result('maker/Used-V1', 4, 6, job: TestedJob.plans),
          _result('maker/Other-V2', 6, 6, job: TestedJob.plans),
        ]),
      ),
      'Quality uses the weakest model for reviews. Other got them all right.',
    );
  });

  test('does not call a model the weakest when another did as badly', () {
    expect(
      modelTestSentence(
        _tests([
          _result('maker/Used-V1', 7, 14),
          _result('maker/Third', 7, 14),
          _result('maker/Other-V2', 13, 14),
        ]),
      ),
      'Quality uses a weaker model for reviews. Other got 13 of 14 right.',
    );
  });

  test('names a model that is as good for clearly less', () {
    final tests = _tests([
      _result('maker/Used-V1', 10, 14, usd: 2),
      _result('maker/Other-V2', 11, 14, usd: 0.5),
      // Cheaper still, but it gets fewer right.
      _result('maker/Weak', 9, 14, usd: 0.1),
    ]);
    final verdict = jobVerdicts(tests).single;
    expect((verdict.better, verdict.cheaper?.model), (null, 'maker/Other-V2'));
    expect(
      modelTestSentence(tests),
      'Other is as good for reviews as Used, and costs 77% less.',
    );
  });

  test('counts the wrong tries in the price of a right answer', () {
    final week = _tests([
      _result('maker/Low', 1, 10, usd: 0.5),
      _result('maker/High', 10, 10, usd: 1),
      _result('maker/Never', 0, 10, usd: 0.1),
    ]).weeks.single;
    final scores = byPrice(weekScores(week, TestedJob.reviews));
    expect(scores.map(usdPerRight), [0.1, 0.5, null]);
  });

  test('puts a job with a better model first, then one with a cheaper', () {
    final tests = _tests([
      _result('maker/Used-V1', 6, 6),
      _result('maker/Other-V2', 6, 6, usd: 0.1),
      _result('maker/Used-V1', 3, 6, job: TestedJob.plans),
      _result('maker/Other-V2', 6, 6, job: TestedJob.plans),
    ]);
    expect(jobVerdicts(tests).map((verdict) => verdict.job), [
      TestedJob.plans,
      TestedJob.reviews,
    ]);
  });

  test('keeps the last score of a model that is not tested every week', () {
    final tests = ModelTests(
      weeks: [
        TestWeek(
          week: '2026-12-13',
          results: [_result('maker/Dear', 9, 9), _result('maker/A', 1, 9)],
        ),
        TestWeek(week: '2026-12-20', results: [_result('maker/A', 8, 9)]),
      ],
      inUse: const {},
    );
    expect(
      newestScores(
        tests,
        TestedJob.reviews,
      ).map((score) => (score.model, score.week, score.correct)),
      [('maker/Dear', '2026-12-13', 9), ('maker/A', '2026-12-20', 8)],
    );
    expect(jobVerdicts(tests).single.week, '2026-12-20');
  });

  test('writes small amounts so that they can be compared', () {
    expect([1.2, 0.123, 0.0251, 0.0009, 0.00001].map(formatSmallUsd), [
      r'$1.20',
      '12¢',
      '2.5¢',
      '0.09¢',
      'under 0.01¢',
    ]);
  });

  test('says so when no other model does clearly better', () {
    final tests = _tests([
      _result('maker/Used-V1', 12, 14),
      _result('maker/Other-V2', 13, 14),
    ]);
    expect(
      modelTestSentence(tests),
      'No other model does clearly better than the ones we use.',
    );
    expect(jobVerdicts(tests).single.isBest, isFalse);
  });

  test('gives no verdict from a few answers', () {
    final tests = _tests([
      _result('maker/Used-V1', 1, 5),
      _result('maker/Other-V2', 5, 5),
    ]);
    expect(jobVerdicts(tests).single.better, isNull);
    expect(
      modelTestSentence(tests),
      'It is too early to say which model is best for which job.',
    );
  });

  test('gives no verdict on a model that was not tested', () {
    final verdict = jobVerdicts(_tests([_result('maker/Other-V2', 9, 9)]))
        .single;
    expect((verdict.used, verdict.better, verdict.isBest), (null, null, false));
  });

  test('says so before the first test', () {
    expect(
      modelTestSentence(const ModelTests(weeks: [], inUse: {})),
      'The models have no test results yet.',
    );
  });

  test('keeps Claude out of the ranking', () {
    final week = _tests([
      _result('maker/A', 3, 4),
      _result('claude-1', 7, 7, isBaseline: true),
      _result('claude-2', 2, 3, job: TestedJob.plans, isBaseline: true),
    ]).weeks.single;
    expect(weekScores(week, TestedJob.reviews).map((score) => score.model), [
      'maker/A',
    ]);
    final claude = baselineScore(week, TestedJob.reviews)!;
    expect((claude.model, claude.correct, claude.total), ('Claude', 7, 7));
    expect(baselineScore(week, TestedJob.chat), isNull);
  });

  test('puts the cheaper of two equal models first', () {
    final week = _tests([
      _result('maker/Dear', 3, 4, usd: 2),
      _result('maker/Cheap', 3, 4, usd: 1),
    ]).weeks.single;
    expect(weekScores(week, TestedJob.reviews).first.model, 'maker/Cheap');
  });

  test("shortens a model's name to the words", () {
    expect(
      [
        'deepseek-ai/DeepSeek-V4.1-Flash-1017',
        'moonshotai/Kimi-K2.6',
        'Qwen/Qwen3-Coder-480B-A35B-Instruct-Turbo',
        'maker/model-2',
        'maker/7',
      ].map(shortModelName),
      ['DeepSeek Flash', 'Kimi', 'Qwen3 Coder', 'model', '7'],
    );
  });
}
