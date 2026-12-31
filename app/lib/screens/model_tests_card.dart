import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/carousel.dart';
import 'package:foreman_app/design/line_chart.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/told_card.dart';
import 'package:foreman_app/screens/client_scope.dart';
import 'package:foreman_app/screens/error_line.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/screens/undo_pill.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/model_tests.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// Which model is best for which job, from the weekly model test (Foreman's ADR 0132, D-656),
/// told by the team.
class ModelTestsCard extends StatelessWidget {
  const ModelTestsCard(this.tests, {super.key});

  final ModelTests tests;

  @override
  Widget build(BuildContext context) {
    final verdicts = jobVerdicts(tests);
    final chartColors = context.colors.chartColors;
    // A model keeps its colour in every graph and every week.
    final colors = {
      for (final (index, model) in testedModels(tests).indexed)
        model: index < chartColors.length
            ? chartColors[index]
            : context.colors.chartRest,
    };
    return ToldCard(
      persona: Persona.team,
      sentence: modelTestSentence(tests),
      preview: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s4,
        children: [for (final verdict in verdicts) _JobRow(verdict)],
      ),
      details: [
        Carousel(
          label: 'Weekly model test',
          slides: [
            Slide(
              'Which model for which job',
              _Jobs(tests, verdicts, colors: colors),
            ),
            Slide('Score and price', _Ranking(tests, colors: colors)),
            Slide('Week by week', _Weeks(tests, colors: colors)),
          ],
        ),
      ],
    );
  }
}

typedef _ModelColors = Map<String, Color>;

String _outOf(ModelScore score) => '${score.correct} of ${score.total}';

/// One job, with how the model that does it now compares.
class _JobRow extends StatelessWidget {
  const _JobRow(this.verdict);

  final JobVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final JobVerdict(:job, :inUse, :used, :better, :isTooEarly, :isBest) =
        verdict;
    final muted = context.text.bodySmall!.copyWith(
      color: context.colors.textMuted,
    );
    final (words, style) = switch (better) {
      final other? => (
        '${shortModelName(other.model)} got ${_outOf(other)}',
        muted.copyWith(
          color: context.colors.warning,
          fontWeight: FontWeight.w700,
        ),
      ),
      null when used == null => ('not tested', muted),
      null when isTooEarly => ('too few to say', muted),
      null => (isBest ? 'best so far' : 'close to the best', muted),
    };
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.s3,
        children: [
          PersonaAvatar(job.persona),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: Space.s2,
                  children: [
                    Expanded(
                      child: Text(job.title, style: context.text.labelLarge),
                    ),
                    if (used != null)
                      Text(_outOf(used), style: context.text.labelLarge),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: Space.s2,
                  children: [
                    if (inUse != null)
                      Text(shortModelName(inUse), style: muted),
                    Text(words, style: style),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A graph's title, with the week that it is about.
class _WeekHeader extends StatelessWidget {
  const _WeekHeader(this.title, {required this.week});

  final String title;
  final TestWeek? week;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: Space.s2,
    children: [
      Text(title, style: context.text.titleMedium),
      if (week case TestWeek(:final week))
        Text(
          'week of ${shortDate(week)}',
          style: context.text.bodySmall!.copyWith(
            color: context.colors.textMuted,
          ),
        ),
    ],
  );
}

class _Jobs extends StatelessWidget {
  const _Jobs(this.tests, this.verdicts, {required this.colors});

  final ModelTests tests;
  final List<JobVerdict> verdicts;
  final _ModelColors colors;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.s4,
    children: [
      _WeekHeader('Which model for which job', week: latestTest(tests)),
      for (final verdict in verdicts)
        if (verdict case JobVerdict(:final job, :final scores, :final inUse))
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.s2,
            children: [
              Row(
                spacing: Space.s2,
                children: [
                  PersonaAvatar(job.persona, size: PersonaAvatarSize.small),
                  Expanded(
                    child: Text(job.title, style: context.text.labelLarge),
                  ),
                ],
              ),
              BarList(full: 1, [
                for (final score in scores)
                  Bar(
                    label: shortModelName(score.model),
                    tag: score.model == inUse ? 'in use' : null,
                    value: shareRight(score),
                    text: _outOf(score),
                    color: colors[score.model],
                    inside:
                        score.model != inUse && tests.canUse(score.model, job)
                        ? _UseModel(verdict, score)
                        : null,
                  ),
              ]),
            ],
          ),
      QuietNote(
        '${tests.choices.values.any((models) => models.isNotEmpty) ? 'Tap another model to give it the job. ' : ''}'
        'These are few answers, so a clue and not proof. Three weeks in a row '
        'says more.',
      ),
    ],
  );
}

/// What it means to give a job to another model, and the button that does it.
class _UseModel extends StatefulWidget {
  const _UseModel(this.verdict, this.score);

  final JobVerdict verdict;
  final ModelScore score;

  @override
  State<_UseModel> createState() => _UseModelState();
}

class _UseModelState extends State<_UseModel> with RunsCommands {
  bool _isBusy = false;

  Future<void> _use() async {
    final _UseModel(:verdict, :score) = widget;
    final JobVerdict(:job, inUse: before) = verdict;
    final client = ClientScope.of(context).client;
    setState(() => _isBusy = true);
    final taken = await run(client.useModel(job, score.model));
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (!taken || before == null) return;
    showUndoPill(
      context,
      '${job.title}: ${shortModelName(score.model)}',
      undo: () => client.useModel(job, before),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _UseModel(:verdict, :score) = widget;
    final name = shortModelName(score.model);
    final cost = switch (verdict.used) {
      null => '',
      final used =>
        'In this test it cost ${formatUsd(score.usd)}, and '
            '${shortModelName(used.model)} ${formatUsd(used.usd)}. ',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.s3,
      children: [
        Text(
          '${cost}What runs now keeps its model. The next run uses $name.',
          style: context.text.bodySmall!.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        FilledButton(
          onPressed: _isBusy ? null : _use,
          child: Text('Use $name'),
        ),
        if (commandError case final error?) ErrorLine(error),
      ],
    );
  }
}

class _Ranking extends StatelessWidget {
  const _Ranking(this.tests, {required this.colors});

  final ModelTests tests;
  final _ModelColors colors;

  @override
  Widget build(BuildContext context) {
    final week = latestTest(tests);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s4,
      children: [
        _WeekHeader('Score and price', week: week),
        BarList(full: 1, [
          if (week != null)
            for (final score in modelScores(week))
              Bar(
                label: shortModelName(score.model),
                detail: '${formatUsd(score.usd)}, ${_usedFor(score.model)}',
                value: shareRight(score),
                text: _outOf(score),
                color: colors[score.model],
              ),
        ]),
        const QuietNote(
          'Every model gets the same questions, so this is a fair comparison. '
          'The price is for the whole test.',
        ),
      ],
    );
  }

  String _usedFor(String model) {
    final jobs = [
      for (final job in TestedJob.values)
        if (tests.inUse[job] == model) job.title.toLowerCase(),
    ];
    return jobs.isEmpty ? 'not in use' : 'used for ${jobs.join(' and ')}';
  }
}

/// The share of right answers over the weeks, with the scores of the week Didi picks.
class _Weeks extends StatefulWidget {
  const _Weeks(this.tests, {required this.colors});

  final ModelTests tests;
  final _ModelColors colors;

  @override
  State<_Weeks> createState() => _WeeksState();
}

class _WeeksState extends State<_Weeks> {
  /// The week Didi picked. Null is the newest.
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final _Weeks(:tests, :colors) = widget;
    final ModelTests(:weeks) = tests;
    if (weeks.isEmpty) return const _WeekHeader('Week by week', week: null);
    final baselineColor = context.colors.chartRest;
    final chosen = weeks.firstWhere(
      (week) => week.week == _picked,
      orElse: () => weeks.last,
    );
    final scores = modelScores(chosen);
    final baseline = baselineScore(chosen);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s4,
      children: [
        _WeekHeader('Week by week', week: chosen),
        LineChart(
          name: 'Right answers by week',
          days: [for (final TestWeek(:week) in weeks) shortDate(week)],
          chosen: weeks.indexOf(chosen),
          onChoose: (index) => setState(() => _picked = weeks[index].week),
          top: (value: 1, label: '100%'),
          lines: [
            ChartLine(
              color: baselineColor,
              values: [for (final week in weeks) _share(baselineScore(week))],
            ),
            for (final MapEntry(key: model, value: color) in colors.entries)
              ChartLine(
                color: color,
                values: [
                  for (final week in weeks)
                    _share(
                      modelScores(week)
                          .where((score) => score.model == model)
                          .firstOrNull,
                    ),
                ],
              ),
          ],
        ),
        if (scores.isEmpty && baseline == null)
          const QuietNote('This week has no results.')
        else
          BarList(full: 1, [
            for (final score in scores)
              Bar(
                label: shortModelName(score.model),
                value: shareRight(score),
                text: _outOf(score),
                color: colors[score.model],
              ),
            if (baseline != null)
              Bar(
                label: baseline.model,
                value: shareRight(baseline),
                text: _outOf(baseline),
                color: baselineColor,
              ),
          ]),
        const QuietNote(
          'Claude takes the test once a month, to compare with. A break in the '
          'lines is a week without results.',
        ),
      ],
    );
  }

  double? _share(ModelScore? score) => score == null ? null : shareRight(score);
}
