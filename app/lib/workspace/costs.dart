import 'package:foreman_app/workspace/types.dart';

// The sums behind the cost card and Insights.

String formatUsd(num usd) => '\$${usd.toStringAsFixed(2)}';

double totalCost(Iterable<CostEntry> costs) =>
    costs.fold(0, (sum, entry) => sum + entry.usd);

/// The total for each of [keys], in their order, by what [field] reads from an entry.
List<({K key, double usd})> costBy<K>(
  List<CostEntry> costs,
  K Function(CostEntry) field,
  Iterable<K> keys,
) => [
  for (final key in keys)
    (key: key, usd: totalCost(costs.where((entry) => field(entry) == key))),
];

String dayOf(DateTime moment) =>
    moment.toUtc().toIso8601String().substring(0, 10);

/// The seven days that end [today], oldest first.
List<String> weekEnding(String today) {
  final end = DateTime.parse('${today}T00:00:00Z');
  return [
    for (var ago = 6; ago >= 0; ago--) dayOf(end.subtract(Duration(days: ago))),
  ];
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "Today", or the weekday such as "Mon".
String dayLabel(String day, String today) => day == today
    ? 'Today'
    : _weekdays[DateTime.parse('${day}T00:00:00Z').weekday - 1];
