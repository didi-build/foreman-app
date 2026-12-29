import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';

// The sums behind the graphs in Insights (Foreman's ADR 0132).

/// The days the graphs show, today included.
const usageDays = 30;

/// The thirty days that end [today], oldest first.
List<String> usageDaysEnding(String today) => daysEnding(today, usageDays);

/// What one model used over the whole time.
typedef ModelTotal = ({String model, double usd, int requests});

/// Every model with its totals, the one that cost most first.
List<ModelTotal> modelTotals(List<ModelUse> uses) {
  final totals = <String, ModelTotal>{};
  for (final ModelUse(:model, :usd, :requests) in uses) {
    final (model: _, usd: usdBefore, requests: requestsBefore) =
        totals[model] ?? (model: model, usd: 0, requests: 0);
    totals[model] = (
      model: model,
      usd: usdBefore + usd,
      requests: requestsBefore + requests,
    );
  }
  return totals.values.toList()..sort((a, b) {
    final byCost = b.usd.compareTo(a.usd);
    return byCost != 0 ? byCost : a.model.compareTo(b.model);
  });
}

/// A round amount beside a grid line: "$5", or "$0.50" when it is not whole.
String formatAxisUsd(double usd) =>
    usd == usd.roundToDouble() ? '\$${usd.round()}' : formatUsd(usd);

/// An amount in little room: "$54", or "$1.47" under ten dollars when it is not whole.
String formatShortUsd(double usd) =>
    usd >= 10 ? '\$${usd.round()}' : formatAxisUsd(usd);

/// A model's name without its maker: "DeepSeek-V4-Pro" for "deepseek-ai/DeepSeek-V4-Pro".
String modelName(String model) => model.substring(model.lastIndexOf('/') + 1);

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "Dec 5".
String shortDate(String day) =>
    '${_months[int.parse(day.substring(5, 7)) - 1]} '
    '${int.parse(day.substring(8, 10))}';

/// "Dec 5, 3 PM", on Didi's clock.
String shortHour(DateTime moment) {
  final here = moment.toLocal();
  final hour = here.hour % 12 == 0 ? 12 : here.hour % 12;
  return '${_months[here.month - 1]} ${here.day}, $hour '
      '${here.hour < 12 ? 'AM' : 'PM'}';
}

/// "December" for "2026-12".
String monthName(String month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][int.parse(month.substring(5)) - 1];

/// "12,670".
String formatCount(int count) =>
    '$count'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

/// "950", "12.7K" or "292.9M".
String formatCompact(num count) => switch (count) {
  >= 999950 => '${_oneDecimal(count / 1e6)}M',
  >= 1000 => '${_oneDecimal(count / 1e3)}K',
  _ => '${count.round()}',
};

String _oneDecimal(num value) =>
    value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
