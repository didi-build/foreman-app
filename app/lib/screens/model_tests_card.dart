import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/carousel.dart';
import 'package:foreman_app/design/line_chart.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/told_card.dart';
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
      for (final JobVerdict(:job, :scores, :inUse) in verdicts)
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
                ),
            ]),
          ],
        ),
      const QuietNote(
        'Few answers, so a clue and not proof. Three weeks in a row says more.',
      ),
    ],
  );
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
