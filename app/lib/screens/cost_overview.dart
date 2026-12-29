import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/chart_legend.dart';
import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/told_card.dart';
import 'package:foreman_app/screens/hosting_bill_section.dart';
import 'package:foreman_app/screens/models_section.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/sentences.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// What everything costs, by day and by part (Foreman's ADR 0132, D-616), told by Foreman. A part with
/// more to show opens in place (D-646).
class CostOverview extends StatelessWidget {
  const CostOverview(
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
  Widget build(BuildContext context) {
    final Usage(:models, :bills, :hostingBill) = usage;
    final ForemanColors(:chartColors, :chartRest) = context.colors;
    final [firstBill, modelsColor, ...] = chartColors;
    Color billColor(FixedBill bill) =>
        bill.id == digitalOcean ? firstBill : chartRest;
    final (servers: serversUsd, models: modelsUsd, other: otherUsd) = costParts(
      usage,
    );
    final columns = [
      for (final day in usageDaysEnding(today))
        ChartColumn(
          label: shortDate(day),
          parts: [
            for (final bill in bills)
              (value: bill.usdPerMonth / usageDays, color: billColor(bill)),
            (
              value: models
                  .where((use) => use.day == day)
                  .fold(0, (sum, use) => sum + use.usd),
              color: modelsColor,
            ),
          ],
        ),
    ];
    final bars = [
      for (final bill in bills)
        Bar(
          label: bill.name,
          detail: bill.detail,
          value: bill.usdPerMonth,
          text: formatUsd(bill.usdPerMonth),
          color: billColor(bill),
          inside: bill.id == digitalOcean && hostingBill != null
              ? HostingBillSection(hostingBill)
              : null,
        ),
      Bar(
        label: 'Models',
        detail: 'agents, chat and model test',
        value: modelsUsd,
        text: formatUsd(modelsUsd),
        color: modelsColor,
        inside: ModelsSection(usage, projects: projects, today: today),
      ),
    ]..sort((a, b) => b.value.compareTo(a.value));

    return ToldCard(
      persona: Persona.foreman,
      sentence: costSentence(usage),
      preview: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s3,
        children: [
          MiniColumnChart(name: 'All costs by day', columns: columns),
          ChartLegend([
            for (final (name, usd, color) in [
              ('Servers', serversUsd, firstBill),
              ('Models', modelsUsd, modelsColor),
              ('Other', otherUsd, chartRest),
            ])
              if (usd > 0)
                (label: '$name ${formatShortUsd(usd)}', color: color),
          ]),
        ],
      ),
      details: [
        ColumnChart(
          name: 'All costs by day',
          format: formatUsd,
          formatAxis: formatAxisUsd,
          columns: columns,
        ),
        BarList(bars),
        QuietNote(
          bills.isEmpty
              ? 'Hosting is not counted yet.'
              : hostingBill == null
              ? 'Hosting is estimated from list prices, spread over the days. '
                    'Windmill is not counted.'
              : 'DigitalOcean is its own bill, with tax, spread over the days. '
                    'Windmill is not counted.',
        ),
      ],
    );
  }
}
