import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/carousel.dart';
import 'package:foreman_app/design/line_chart.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/told_card.dart';
import 'package:foreman_app/design/view_choice.dart';
import 'package:foreman_app/screens/client_scope.dart';
import 'package:foreman_app/screens/error_line.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/screens/undo_pill.dart';
import 'package:foreman_app/workspace/model_tests.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// How many jobs show before the card opens.
const _jobsInPreview = 3;

/// Which model is best for which job, from the weekly model test (Foreman's ADR 0132, D-656, and
/// ADR 0141), told by the team.
class ModelTestsCard extends StatelessWidget {
  const ModelTestsCard(this.tests, {super.key});

  final ModelTests tests;

  @override
  Widget build(BuildContext context) {
    final verdicts = jobVerdicts(tests);
    final more = verdicts.length - _jobsInPreview;
    return ToldCard(
      persona: Persona.team,
      sentence: modelTestSentence(tests),
      preview: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s4,
        children: [
          for (final verdict in verdicts.take(_jobsInPreview)) _JobRow(verdict),
          if (more > 0)
            Text(
              more == 1 ? 'And 1 more job' : 'And $more more jobs',
              style: context.text.bodySmall!.copyWith(
                color: context.colors.textMuted,
              ),
            ),
        ],
      ),
      details: [
        if (verdicts.isEmpty)
          const QuietNote('The first test runs on Sunday.')
        else
          _Details(tests, verdicts),
      ],
    );
  }
}

/// One job at a time, picked above the graphs.
class _Details extends StatefulWidget {
  const _Details(this.tests, this.verdicts);

  final ModelTests tests;
  final List<JobVerdict> verdicts;

  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  /// It starts at the job with most to say, and stays when Didi changes that job's model.
  late TestedJob _job = widget.verdicts.first.job;

  @override
  Widget build(BuildContext context) {
    final _Details(:tests, :verdicts) = widget;
    final verdict = verdicts.firstWhere(
      (one) => one.job == _job,
      orElse: () => verdicts.first,
    );
    final chartColors = context.colors.chartColors;
    // A model keeps its colour in a job's graphs. The one in use comes first, and the ones after
    // the best few share a quiet colour.
    final ranked = [
      ?verdict.used,
      ...verdict.scores.where((score) => score != verdict.used),
    ];
    final colors = {
      for (final (index, score) in ranked.take(chartColors.length).indexed)
        score.model: chartColors[index],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s4,
      children: [
        FilterRow<TestedJob>(
          label: 'Jobs',
          options: [
            // In a fixed order, so that a job stays where it was.
            for (final job in TestedJob.values)
              if (verdicts.any((one) => one.job == job))
                ViewOption(job, job.title),
          ],
          value: verdict.job,
          onChanged: (job) => setState(() => _job = job),
        ),
        Carousel(
          key: ValueKey(verdict.job),
          label: 'Weekly model test',
          slides: [
            Slide('Right answers', _Scores(tests, verdict, colors: colors)),
            Slide('Price of a right answer', _Prices(verdict, colors: colors)),
            Slide('Week by week', _Weeks(tests, verdict, colors: colors)),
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
    final JobVerdict(
      :job,
      :inUse,
      :used,
      :better,
      :cheaper,
      :saving,
      :isTooEarly,
      :isBest,
    ) = verdict;
    final muted = context.text.bodySmall!.copyWith(
      color: context.colors.textMuted,
    );
    final notable = muted.copyWith(
      color: context.colors.warning,
      fontWeight: FontWeight.w700,
    );
    final (words, style) = switch (better) {
      final other? => (
        '${shortModelName(other.model)} got ${_outOf(other)}',
        notable,
      ),
      null when cheaper != null => (
        '${shortModelName(cheaper.model)} costs ${formatSaving(saving)} less',
        notable,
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

  /// Its Sunday, as YYYY-MM-DD.
  final String week;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: Space.s2,
    children: [
      Text(title, style: context.text.titleMedium),
      Text(
        'week of ${shortDate(week)}',
        style: context.text.bodySmall!.copyWith(
          color: context.colors.textMuted,
        ),
      ),
    ],
  );
}

/// How many answers each model got right at the job, and the button that gives it the job.
class _Scores extends StatelessWidget {
  const _Scores(this.tests, this.verdict, {required this.colors});

  final ModelTests tests;
  final JobVerdict verdict;
  final _ModelColors colors;

  @override
  Widget build(BuildContext context) {
    final JobVerdict(:job, :scores, :inUse, :week) = verdict;
    bool canUse(ModelScore score) =>
        score.model != inUse && tests.canUse(score.model, job);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s4,
      children: [
        _WeekHeader('Right answers', week: week),
        BarList(full: 1, [
          for (final score in scores)
            Bar(
              label: shortModelName(score.model),
              tag: score.model == inUse ? 'in use' : null,
              detail: score.week == week
                  ? null
                  : 'tested the week of ${shortDate(score.week)}',
              value: shareRight(score),
              text: _outOf(score),
              color: colors[score.model] ?? context.colors.chartRest,
              inside: canUse(score) ? _UseModel(verdict, score) : null,
            ),
        ]),
        QuietNote(
          '${scores.any(canUse) ? 'Tap another model to give it the job. ' : ''}'
          'These are few answers, so a clue and not proof. Three weeks in a '
          'row says more.',
        ),
      ],
    );
  }
}

/// What one right answer of each model costs, the cheapest first.
class _Prices extends StatelessWidget {
  const _Prices(this.verdict, {required this.colors});

  final JobVerdict verdict;
  final _ModelColors colors;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.s4,
    children: [
      _WeekHeader('Price of a right answer', week: verdict.week),
      BarList([
        for (final score in byPrice(verdict.scores))
          Bar(
            label: shortModelName(score.model),
            tag: score.model == verdict.inUse ? 'in use' : null,
            detail: '${_outOf(score)} right',
            value: usdPerRight(score) ?? 0,
            text: switch (usdPerRight(score)) {
              null => 'none right',
              final usd => formatSmallUsd(usd),
            },
            color: colors[score.model] ?? context.colors.chartRest,
          ),
      ]),
      const QuietNote(
        'This is all that a model cost in the test, divided by its right '
        'answers, so a wrong try counts too. The checks and new tries that '
        'follow a wrong answer come on top.',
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
    final cost = switch ((usdPerRight(score), verdict.used)) {
      (final own?, final used?) when usdPerRight(used) != null =>
        'A right answer cost ${formatSmallUsd(own)} in the test, and '
            '${formatSmallUsd(usdPerRight(used)!)} with '
            '${shortModelName(used.model)}. ',
      _ => '',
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

/// The share of right answers over the weeks, with the scores of the week Didi picks.
class _Weeks extends StatefulWidget {
  const _Weeks(this.tests, this.verdict, {required this.colors});

  final ModelTests tests;
  final JobVerdict verdict;
  final _ModelColors colors;

  @override
  State<_Weeks> createState() => _WeeksState();
}

class _WeeksState extends State<_Weeks> {
  /// The week Didi picked. Null is the newest.
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final _Weeks(:tests, :verdict, :colors) = widget;
    final ModelTests(:weeks) = tests;
    final JobVerdict(:job, week: newest) = verdict;
    final baselineColor = context.colors.chartRest;
    final chosen = weeks.firstWhere(
      (week) => week.week == (_picked ?? newest),
      orElse: () => weeks.last,
    );
    final scores = weekScores(chosen, job);
    final baseline = baselineScore(chosen, job);
    final hasClaude = weeks.any((week) => baselineScore(week, job) != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s4,
      children: [
        _WeekHeader('Week by week', week: chosen.week),
        LineChart(
          name: 'Right answers by week',
          days: [for (final TestWeek(:week) in weeks) shortDate(week)],
          chosen: weeks.indexOf(chosen),
          onChoose: (index) => setState(() => _picked = weeks[index].week),
          top: (value: 1, label: '100%'),
          lines: [
            ChartLine(
              color: baselineColor,
              values: [
                for (final week in weeks) _share(baselineScore(week, job)),
              ],
            ),
            for (final MapEntry(key: model, value: color) in colors.entries)
              ChartLine(
                color: color,
                values: [
                  for (final week in weeks)
                    _share(
                      weekScores(
                        week,
                        job,
                      ).where((score) => score.model == model).firstOrNull,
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
                color: colors[score.model] ?? baselineColor,
              ),
            if (baseline != null)
              Bar(
                label: baseline.model,
                value: shareRight(baseline),
                text: _outOf(baseline),
                color: baselineColor,
              ),
          ]),
        QuietNote(
          '${hasClaude ? 'Claude takes the test once a month, to compare with. ' : ''}'
          'The model in use and the cheaper ones are tested every week, the '
          'dearer ones once a month. One that keeps losing to a cheaper model '
          'is not tested again.',
        ),
      ],
    );
  }

  double? _share(ModelScore? score) => score == null ? null : shareRight(score);
}
