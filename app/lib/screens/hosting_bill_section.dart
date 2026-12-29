import 'package:foreman_app/design/amount_section.dart';
import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// DigitalOcean's own bill for the month (Foreman's ADR 0132, D-649).
class HostingBillSection extends StatelessWidget {
  const HostingBillSection(this.bill, {super.key});

  final HostingBill bill;

  @override
  Widget build(BuildContext context) {
    final HostingBill(:month, :usd, :taxUsd, :billedThrough) = bill;
    final [color, ...] = context.colors.chartColors;
    return AmountSection(
      title: 'Bill for ${monthName(month)}',
      headline: formatUsd(usd),
      detail: bill.isWholeMonth
          ? 'the whole month'
          : 'up to ${shortDate(localDayOf(billedThrough))}',
      children: [
        BarList(full: usd, [
          Bar(
            label: 'Servers and disks',
            value: usd - taxUsd,
            text: formatUsd(usd - taxUsd),
            color: color,
          ),
          Bar(
            label: 'Tax',
            value: taxUsd,
            text: formatUsd(taxUsd),
            color: context.colors.chartRest,
          ),
        ]),
      ],
    );
  }
}
