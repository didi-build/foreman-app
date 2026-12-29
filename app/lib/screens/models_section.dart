import 'package:foreman_app/design/amount_section.dart';
import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/carousel.dart';
import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/view_choice.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// The models named in the list. The rest are one line.
const _namedModels = 4;

/// The graphs of what the models use, for everything or for some projects (Foreman's ADR 0132).
class ModelsSection extends StatefulWidget {
  const ModelsSection(
    this.usage, {
    required this.projects,
    required this.today,
    super.key,
  });

  final Usage usage;

  /// Those that used a model.
  final List<Project> projects;
  final String today;

  @override
  State<ModelsSection> createState() => _ModelsSectionState();
}

class _ModelsSectionState extends State<ModelsSection> {
  /// The ids of the projects Didi picked, null for the main chat. None shows everything.
  final _picked = <String?>{};

  @override
  Widget build(BuildContext context) {
    final ModelsSection(:usage, :projects, :today) = widget;
    final Usage(:byProject, :billedThrough) = usage;
    final uses = _picked.isEmpty
        ? usage.models
        : byProject.where((use) => _picked.contains(use.projectId)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s4,
      children: [
        if (byProject.isNotEmpty)
          FilterToggles<String?>(
            label: 'Projects',
            options: [
              for (final Project(:id, :name) in projects) ViewOption(id, name),
              if (byProject.any((use) => use.projectId == null))
                const ViewOption(null, 'Main chat'),
            ],
            on: _picked,
            onToggle: (id) => setState(
              () => _picked.contains(id) ? _picked.remove(id) : _picked.add(id),
            ),
          ),
        Carousel(
          label: 'Graphs of the models',
          slides: [
            Slide('Spending', _Spending(uses, all: usage.models, today: today)),
            Slide('Requests', _Requests(uses, today: today)),
            Slide('Tokens', _Tokens(uses, today: today)),
          ],
        ),
        QuietNote(
          _picked.isNotEmpty
              ? "Foreman's own count: the agents and the chat. DeepInfra's "
                    'bill names no project.'
              : switch (billedThrough) {
                  null =>
                    "Foreman's own count, with the weekly model test. "
                        "DeepInfra's bill can be higher.",
                  final day =>
                    "From DeepInfra's own bill up to ${shortDate(day)}. "
                        "After that it is Foreman's count.",
                },
        ),
      ],
    );
  }
}

class _Spending extends StatelessWidget {
  const _Spending(this.uses, {required this.all, required this.today});

  final List<ModelUse> uses;

  /// What every project used, which says which models have a colour.
  final List<ModelUse> all;
  final String today;

  @override
  Widget build(BuildContext context) {
    final ForemanColors(:chartColors, :chartRest) = context.colors;
    final totals = modelTotals(uses);
    // The three models that cost most overall have a colour of their own, and a filter does not
    // change it.
    final colorOf = {
      for (final (index, (:model, usd: _, requests: _)) in modelTotals(
        all,
      ).take(chartColors.length).indexed)
        model: chartColors[index],
    };
    double usdOf(String day, bool Function(String model) counts) => uses
        .where((use) => use.day == day && counts(use.model))
        .fold(0, (sum, use) => sum + use.usd);
    final named = totals.take(_namedModels);
    final others = totals.skip(_namedModels);
    final othersUsd = others.fold<double>(0, (sum, total) => sum + total.usd);

    return AmountSection(
      title: 'Spending',
      headline: formatUsd(totals.fold<double>(0, (sum, one) => sum + one.usd)),
      detail: 'last $usageDays days',
      children: [
        ColumnChart(
          name: 'Spending by day',
          format: formatUsd,
          formatAxis: formatAxisUsd,
          columns: [
            for (final day in usageDaysEnding(today))
              ChartColumn(
                label: shortDate(day),
                parts: [
                  for (final MapEntry(key: model, value: color)
                      in colorOf.entries)
                    (value: usdOf(day, (one) => one == model), color: color),
                  (
                    value: usdOf(day, (one) => !colorOf.containsKey(one)),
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
              color: colorOf[model] ?? chartRest,
            ),
          if (others.isNotEmpty)
            Bar(
              label: 'All others',
              value: othersUsd,
              text: formatUsd(othersUsd),
              color: chartRest,
            ),
        ]),
      ],
    );
  }
}

class _Requests extends StatelessWidget {
  const _Requests(this.uses, {required this.today});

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
    return AmountSection(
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

class _Tokens extends StatelessWidget {
  const _Tokens(this.uses, {required this.today});

  final List<ModelUse> uses;
  final String today;

  @override
  Widget build(BuildContext context) {
    final ForemanColors(:chartColors, :chartRest) = context.colors;
    final [cachedColor, newColor, ...] = chartColors;
    // Tokens read again from the cache cost far less than new ones, so they are apart.
    final kinds = [
      (
        name: 'Read again from the cache',
        color: cachedColor,
        of: (ModelUse use) => use.cachedTokens,
      ),
      (
        name: 'Read',
        color: newColor,
        of: (ModelUse use) => use.inputTokens - use.cachedTokens,
      ),
      (
        name: 'Written',
        color: chartRest,
        of: (ModelUse use) => use.outputTokens,
      ),
    ];
    int sum(Iterable<ModelUse> some, int Function(ModelUse) of) =>
        some.fold(0, (total, use) => total + of(use));
    return AmountSection(
      title: 'Tokens',
      headline: formatCompact(
        kinds.fold(0, (total, kind) => total + sum(uses, kind.of)),
      ),
      detail: 'last $usageDays days',
      children: [
        ColumnChart(
          name: 'Tokens by day',
          format: formatCompact,
          formatAxis: formatCompact,
          columns: [
            for (final day in usageDaysEnding(today))
              ChartColumn(
                label: shortDate(day),
                parts: [
                  for (final (name: _, :color, :of) in kinds)
                    (
                      value: sum(
                        uses.where((use) => use.day == day),
                        of,
                      ).toDouble(),
                      color: color,
                    ),
                ],
              ),
          ],
        ),
        BarList([
          for (final (:name, :color, :of) in kinds)
            Bar(
              label: name,
              value: sum(uses, of).toDouble(),
              text: formatCompact(sum(uses, of)),
              color: color,
            ),
        ]),
      ],
    );
  }
}
