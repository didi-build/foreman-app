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

/// A model's name without its maker: "DeepSeek-V4-Pro" for "deepseek-ai/DeepSeek-V4-Pro".
String modelName(String model) => model.substring(model.lastIndexOf('/') + 1);

/// The days of a month such as "2026-12", oldest first.
List<String> daysOfMonth(String month) {
  final first = DateTime.parse('$month-01T00:00:00Z');
  final count = DateTime.utc(first.year, first.month + 1, 0).day;
  return [
    for (var day = 0; day < count; day++) dayOf(first.add(Duration(days: day))),
  ];
}

const _months = [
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
];

/// "December", for a month or a day in it.
String monthName(String date) => _months[int.parse(date.substring(5, 7)) - 1];

/// "Dec 5".
String shortDate(String day) =>
    '${monthName(day).substring(0, 3)} ${int.parse(day.substring(8, 10))}';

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
