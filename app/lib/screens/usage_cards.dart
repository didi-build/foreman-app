import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// The models named in the list. The rest are one line.
const _namedModels = 4;

/// The graphs of what the models and Windmill use (Foreman's ADR 0132).
class UsageCards extends StatelessWidget {
  const UsageCards(this.usage, {required this.today, super.key});

  final Usage usage;
  final String today;

  @override
  Widget build(BuildContext context) {
    final Usage(:models, :windmill) = usage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s3,
      children: [
        _SpendingCard(models, today: today),
        _RequestsCard(models, today: today),
        _TokensCard(models),
        if (windmill != null) _WindmillCard(windmill),
      ],
    );
  }
}

class _UsageCard extends StatelessWidget {
  const _UsageCard({
    required this.title,
    required this.headline,
    required this.detail,
    required this.children,
  });

  final String title;
  final String headline;
  final String detail;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    children: [
      MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.s1,
          children: [
            Text(title, style: context.text.titleMedium),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              children: [
                Text(headline, style: context.text.headlineSmall),
                Text(
                  detail,
                  style: context.text.bodySmall!.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ...children,
    ],
  );
}

class _SpendingCard extends StatelessWidget {
  const _SpendingCard(this.uses, {required this.today});

  final List<ModelUse> uses;
  final String today;

  @override
  Widget build(BuildContext context) {
    final ForemanColors(:chartColors, :chartRest) = context.colors;
    final totals = modelTotals(uses);
    // The two models that cost most have a colour of their own.
    final colorOf = {
      for (final (index, (:model, usd: _, requests: _)) in totals.indexed)
        model: index < chartColors.length ? chartColors[index] : chartRest,
    };
    double usdOf(String day, bool Function(String model) counts) => uses
        .where((use) => use.day == day && counts(use.model))
        .fold(0, (sum, use) => sum + use.usd);
    final coloured = totals.take(chartColors.length).toList();
    final named = totals.take(_namedModels);
    final others = totals.skip(_namedModels);
    final othersUsd = others.fold<double>(0, (sum, total) => sum + total.usd);

    return _UsageCard(
      title: 'Spending',
      headline: formatUsd(totals.fold<double>(0, (sum, one) => sum + one.usd)),
      detail: 'last $usageDays days',
      children: [
        ColumnChart(
          name: 'Spending by day',
          format: formatUsd,
          formatAxis: _axisUsd,
          columns: [
            for (final day in usageDaysEnding(today))
              ChartColumn(
                label: shortDate(day),
                parts: [
                  for (final (:model, usd: _, requests: _) in coloured)
                    (
                      value: usdOf(day, (one) => one == model),
                      color: colorOf[model]!,
                    ),
                  (
                    value: usdOf(day, (one) => colorOf[one] == chartRest),
                    color: chartRest,
                  ),
                ],
              ),
          ],
        ),
        BarList([
          for (final (:model, :usd, requests: _) in named)
            Bar(
              label: modelName(model),
              value: usd,
              text: formatUsd(usd),
              color: colorOf[model],
            ),
          if (others.isNotEmpty)
            Bar(
              label: 'All others',
              value: othersUsd,
              text: formatUsd(othersUsd),
              color: chartRest,
            ),
        ]),
        const QuietNote(
          "Foreman's own count, with the weekly model test. "
          "DeepInfra's bill can be higher.",
        ),
      ],
    );
  }

  static String _axisUsd(double usd) =>
      usd == usd.roundToDouble() ? '\$${usd.round()}' : formatUsd(usd);
}

class _RequestsCard extends StatelessWidget {
  const _RequestsCard(this.uses, {required this.today});

  final List<ModelUse> uses;
  final String today;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.chartColors.first;
    int sum(Iterable<ModelUse> some) =>
        some.fold(0, (total, use) => total + use.requests);
    final byRequests = modelTotals(uses)
      ..sort((a, b) => b.requests.compareTo(a.requests));
    final others = byRequests
        .skip(_namedModels)
        .fold<int>(0, (total, one) => total + one.requests);
    Bar bar(String label, int requests) => Bar(
      label: label,
      value: requests.toDouble(),
      text: formatCount(requests),
      color: color,
    );
    return _UsageCard(
      title: 'Requests',
      headline: formatCount(sum(uses)),
      detail: 'last $usageDays days',
      children: [
        ColumnChart(
          name: 'Requests by day',
          format: _count,
          formatAxis: formatCompact,
          columns: [
            for (final day in usageDaysEnding(today))
              ChartColumn(
                label: shortDate(day),
                parts: [
                  (
                    value: sum(uses.where((use) => use.day == day)).toDouble(),
                    color: color,
                  ),
                ],
              ),
          ],
        ),
        BarList([
          for (final (:model, usd: _, :requests) in byRequests.take(
            _namedModels,
          ))
            bar(modelName(model), requests),
          if (byRequests.length > _namedModels) bar('All others', others),
        ]),
      ],
    );
  }
}

String _count(double value) => formatCount(value.round());

class _TokensCard extends StatelessWidget {
  const _TokensCard(this.uses);

  final List<ModelUse> uses;

  @override
  Widget build(BuildContext context) {
    int sum(int Function(ModelUse) field) =>
        uses.fold(0, (total, use) => total + field(use));
    return _UsageCard(
      title: 'Tokens',
      headline: formatCompact(
        sum((use) => use.inputTokens) + sum((use) => use.outputTokens),
      ),
      detail: 'last $usageDays days',
      children: [
        Wrap(
          spacing: Space.s6,
          runSpacing: Space.s3,
          children: [
            for (final (name, count) in [
              ('read', sum((use) => use.inputTokens)),
              ('of it cached', sum((use) => use.cachedTokens)),
              ('written', sum((use) => use.outputTokens)),
            ])
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatCompact(count), style: context.text.titleMedium),
                    Text(
                      name,
                      style: context.text.bodySmall!.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _WindmillCard extends StatelessWidget {
  const _WindmillCard(this.use);

  final WindmillUse use;

  @override
  Widget build(BuildContext context) {
    final WindmillUse(:month, :executions, :usd, :byDay) = use;
    return _UsageCard(
      title: 'Windmill executions',
      headline: formatCount(executions),
      detail: 'in ${monthName(month)}, \$${usd.round()} so far',
      children: [
        if (byDay.isNotEmpty)
          ColumnChart(
            name: 'Windmill executions by day',
            format: _count,
            formatAxis: formatCompact,
            columns: [
              for (final day in daysOfMonth(month))
                ChartColumn(
                  label: shortDate(day),
                  parts: [
                    (
                      value: (byDay[day] ?? 0).toDouble(),
                      color: context.colors.chartColors.first,
                    ),
                  ],
                ),
            ],
          ),
        const QuietNote(
          'Windmill counts each started second of a run. Foreman keeps the days '
          'from the first one it saved, so earlier days have no column.',
        ),
      ],
    );
  }
}
