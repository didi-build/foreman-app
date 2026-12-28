import 'package:foreman_app/design/amount_card.dart';
import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/team.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the team is set up well: what comes back, what finishes, on which model and at what cost
/// (Foreman's ADR 0132, D-617).
class TeamPage extends StatelessWidget {
  const TeamPage(this.team, {super.key});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final totals = personaTotals(team);
    return PageFrame.within(
      title: 'Team Insights',
      otherwise: Paths.insights,
      body: ListView(
        padding: pagePadding,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.s3,
            children: [
              _VerdictCard(team),
              _ReviewsCard(team),
              if (totals.isNotEmpty) ...[
                _RunsCard(totals),
                if (team.modelTest.isNotEmpty) _ModelTestCard(team.modelTest),
                _CostCard(totals, weeks: team.reviews.length),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _VerdictCard extends StatelessWidget {
  const _VerdictCard(this.team);

  final Team team;

  @override
  Widget build(BuildContext context) {
    final (:answer, :why) = teamVerdict(team);
    return SurfaceCard(
      spacing: Space.s1,
      children: [
        Text('Is the team set up well?', style: context.text.titleMedium),
        Text(answer, style: context.text.headlineSmall),
        Text(why),
      ],
    );
  }
}

class _ReviewsCard extends StatelessWidget {
  const _ReviewsCard(this.team);

  final Team team;

  @override
  Widget build(BuildContext context) {
    final [passedColor, sentBackColor, ...] = context.colors.chartColors;
    final (:passed, :sentBack, :all) = reviewTotals(team);
    String count(double value) => formatCount(value.round());
    return AmountCard(
      title: 'Sent back by Quality',
      headline: all == 0 ? 'No reviews' : '${(100 * sentBack / all).round()}%',
      detail: 'last ${team.reviews.length} weeks',
      children: [
        if (all > 0) ...[
          ColumnChart(
            name: 'Reviews by week',
            most: 'Most in the week of',
            format: count,
            formatAxis: count,
            columns: [
              for (final WeekReviews(:week, :passed, :sentBack) in team.reviews)
                ChartColumn(
                  label: shortDate(week),
                  parts: [
                    (value: passed.toDouble(), color: passedColor),
                    (value: sentBack.toDouble(), color: sentBackColor),
                  ],
                ),
            ],
          ),
          BarList(full: all.toDouble(), [
            Bar(
              label: 'Passed',
              value: passed.toDouble(),
              text: formatCount(passed),
              color: passedColor,
            ),
            Bar(
              label: 'Sent back',
              value: sentBack.toDouble(),
              text: formatCount(sentBack),
              color: sentBackColor,
            ),
          ]),
        ],
      ],
    );
  }
}

class _RunsCard extends StatelessWidget {
  const _RunsCard(this.totals);

  final List<PersonaTotal> totals;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    children: [
      Text('Runs that finish, by model', style: context.text.titleMedium),
      for (final (:persona, :finished, :ended, usd: _, :models) in totals) ...[
        MergeSemantics(
          child: Row(
            spacing: Space.s2,
            children: [
              PersonaAvatar(persona, size: PersonaAvatarSize.small),
              Expanded(child: Text(persona.displayName)),
              Text('$finished of $ended', style: context.text.labelLarge),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: Space.s6),
          child: BarList(full: 1, [
            for (final PersonaRuns(:model, :finished, :ended) in models)
              Bar(
                label: modelName(model),
                value: finished / ended,
                text: '$finished of $ended',
              ),
          ]),
        ),
      ],
      const QuietNote(
        'A clue, not a verdict: the models had different work, and fewer than '
        '30 runs is too few to be sure.',
      ),
    ],
  );
}

class _ModelTestCard extends StatelessWidget {
  const _ModelTestCard(this.tests);

  final List<ModelTest> tests;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    children: [
      Text('Weekly model test', style: context.text.titleMedium),
      BarList(full: 1, [
        for (final ModelTest(:model, :correct, :total, :usd) in tests)
          Bar(
            label: modelName(model),
            detail: '${formatUsd(usd)} for the test',
            value: correct / total,
            text: '$correct of $total',
          ),
      ]),
      const QuietNote(
        'Every model gets the same cases, so this is the fair comparison. It '
        'has cases for Quality and Product only.',
      ),
    ],
  );
}

class _CostCard extends StatelessWidget {
  const _CostCard(this.totals, {required this.weeks});

  final List<PersonaTotal> totals;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final byCost = [...totals]..sort((a, b) => b.usd.compareTo(a.usd));
    return AmountCard(
      title: 'Cost per persona',
      headline: formatUsd(byCost.fold<double>(0, (sum, one) => sum + one.usd)),
      detail: 'last $weeks weeks',
      children: [
        BarList([
          for (final (:persona, finished: _, :ended, :usd, models: _) in byCost)
            Bar(
              label: persona.displayName,
              detail: '${formatUsd(usd / ended)} a run',
              value: usd,
              text: formatUsd(usd),
              persona: persona,
            ),
        ]),
      ],
    );
  }
}
