import 'package:foreman_app/design/amount_card.dart';
import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/models_section.dart';
import 'package:foreman_app/screens/servers_section.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// What everything costs, by day and by part (Foreman's ADR 0132, D-616). A part with more to show
/// opens in place (D-646).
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
    final Usage(:models, :bills, :servers) = usage;
    final ForemanColors(:chartColors, :chartRest) = context.colors;
    final [firstBill, modelsColor, ...] = chartColors;
    Color billColor(int index) => index == 0 ? firstBill : chartRest;
    final modelsUsd = models.fold<double>(0, (sum, use) => sum + use.usd);
    final billsUsd = bills.fold<double>(
      0,
      (sum, bill) => sum + bill.usdPerMonth,
    );
    final bars = [
      for (final (index, bill) in bills.indexed)
        Bar(
          label: bill.name,
          detail: bill.detail,
          value: bill.usdPerMonth,
          text: formatUsd(bill.usdPerMonth),
          color: billColor(index),
          inside: bill.id == digitalOcean && servers.isNotEmpty
              ? ServersSection(usage)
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

    return AmountCard(
      title: 'All costs',
      headline: formatUsd(billsUsd + modelsUsd),
      detail: 'last $usageDays days',
      children: [
        ColumnChart(
          name: 'All costs by day',
          format: formatUsd,
          formatAxis: formatAxisUsd,
          columns: [
            for (final day in usageDaysEnding(today))
              ChartColumn(
                label: shortDate(day),
                parts: [
                  for (final (index, bill) in bills.indexed)
                    (
                      value: bill.usdPerMonth / usageDays,
                      color: billColor(index),
                    ),
                  (
                    value: models
                        .where((use) => use.day == day)
                        .fold(0, (sum, use) => sum + use.usd),
                    color: modelsColor,
                  ),
                ],
              ),
          ],
        ),
        BarList(bars),
        QuietNote(
          bills.isEmpty
              ? 'Hosting is not counted yet.'
              : usage.hostingBill == null
              ? 'Hosting is estimated from list prices, spread over the days. '
                    'Windmill is not counted.'
              : 'DigitalOcean is its own bill, with tax, spread over the days. '
                    'Windmill is not counted.',
        ),
      ],
    );
  }
}
