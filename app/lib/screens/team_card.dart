import 'package:foreman_app/design/amount_section.dart';
import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/carousel.dart';
import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/share_ring.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/told_card.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/team.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the team is set up well: what comes back, what finishes, on which model and at what cost
/// (Foreman's ADR 0132, D-618), told by Quality.
class TeamCard extends StatelessWidget {
  const TeamCard(this.team, {super.key});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final (:sentence, :why) = teamVerdict(team);
    final totals = personaTotals(team);
    final (passed: _, :sentBack, all: reviews) = reviewTotals(team);
    return ToldCard(
      persona: Persona.quality,
      sentence: sentence,
      preview: Row(
        spacing: Space.s4,
        children: [
          if (reviews >= enoughReviews)
            ShareRing(sentBack / reviews, color: _sentBackColor(context)),
          Expanded(
            child: Text(
              why,
              style: context.text.bodySmall!.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ),
        ],
      ),
      details: [
        Carousel(
          label: 'Team Insights',
          slides: [
            Slide('Sent back by Quality', _Reviews(team)),
            if (totals.isNotEmpty) ...[
              Slide('Runs that finish, by model', _Runs(totals)),
              if (team.modelTest.isNotEmpty)
                Slide('Weekly model test', _ModelTests(team.modelTest)),
              Slide(
                'Cost per persona',
                _Costs(totals, weeks: team.reviews.length),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// The same colour in the small ring and in the graph of the reviews.
Color _sentBackColor(BuildContext context) => context.colors.chartColors[2];

class _Reviews extends StatelessWidget {
  const _Reviews(this.team);

  final Team team;

  @override
  Widget build(BuildContext context) {
    final passedColor = context.colors.chartColors.first;
    final sentBackColor = _sentBackColor(context);
    final (:passed, :sentBack, :all) = reviewTotals(team);
    String count(double value) => formatCount(value.round());
    return AmountSection(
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

class _Runs extends StatelessWidget {
  const _Runs(this.totals);

  final List<PersonaTotal> totals;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.s3,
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

class _ModelTests extends StatelessWidget {
  const _ModelTests(this.tests);

  final List<ModelTest> tests;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.s3,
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

class _Costs extends StatelessWidget {
  const _Costs(this.totals, {required this.weeks});

  final List<PersonaTotal> totals;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final byCost = [...totals]..sort((a, b) => b.usd.compareTo(a.usd));
    return AmountSection(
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
