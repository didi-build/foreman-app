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

  test('keeps Claude out of the ranking, and adds up its models', () {
    final week = _tests([
      _result('maker/A', 3, 4),
      _result('claude-1', 7, 7, isBaseline: true),
      _result('claude-2', 2, 3, job: TestedJob.plans, isBaseline: true),
    ]).weeks.single;
    expect(modelScores(week).map((score) => score.model), ['maker/A']);
    final claude = baselineScore(week)!;
    expect((claude.correct, claude.total), (9, 10));
  });

  test('puts the cheaper of two equal models first', () {
    final week = _tests([
      _result('maker/Dear', 3, 4, usd: 2),
      _result('maker/Cheap', 3, 4, usd: 1),
    ]).weeks.single;
    expect(modelScores(week).first.model, 'maker/Cheap');
  });

  test('reads the newest week that has results', () {
    final tests = ModelTests(
      weeks: [
        TestWeek(week: '2026-12-13', results: [_result('maker/A', 1, 1)]),
        const TestWeek(week: '2026-12-20', results: []),
      ],
      inUse: const {},
    );
    expect(latestTest(tests)!.week, '2026-12-13');
  });

  test("shortens a model's name to the words", () {
    expect(
      [
        'deepseek-ai/DeepSeek-V4.1-Flash-1017',
        'moonshotai/Kimi-K2.6',
        'maker/model-2',
        'maker/7',
      ].map(shortModelName),
      ['DeepSeek Flash', 'Kimi', 'model', '7'],
    );
  });
}
