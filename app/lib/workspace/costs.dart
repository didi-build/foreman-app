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

/// The total for each project, and for the main chat when that cost something.
List<({String label, double usd})> costByProject(
  List<CostEntry> costs,
  List<Project> projects,
) {
  final totals = costBy(costs, (entry) => entry.projectId, [
    for (final project in projects) project.id,
    null,
  ]);
  return [
    for (final (index, project) in projects.indexed)
      (label: project.name, usd: totals[index].usd),
    if (totals.last.usd > 0) (label: 'Main chat', usd: totals.last.usd),
  ];
}

String dayOf(DateTime moment) =>
    moment.toUtc().toIso8601String().substring(0, 10);

/// The day [moment] falls on where the phone is.
String localDayOf(DateTime moment) {
  final here = moment.toLocal();
  return dayOf(DateTime.utc(here.year, here.month, here.day));
}

/// The [count] days that end [today], oldest first.
List<String> daysEnding(String today, int count) {
  final end = DateTime.parse('${today}T00:00:00Z');
  return [
    for (var ago = count - 1; ago >= 0; ago--)
      dayOf(end.subtract(Duration(days: ago))),
  ];
}

/// Every day from [first] to [last], both included.
List<String> daysBetween(String first, String last) => daysEnding(
  last,
  DateTime.parse('${last}T00:00:00Z')
          .difference(DateTime.parse('${first}T00:00:00Z'))
          .inDays +
      1,
);

/// The seven days that end [today], oldest first.
List<String> weekEnding(String today) => daysEnding(today, 7);

/// The Sundays of the [count] weeks that end with [today]'s, oldest first.
List<String> weeksEnding(String today, int count) {
  final day = DateTime.parse('${today}T00:00:00Z');
  final sunday = day.subtract(Duration(days: day.weekday % 7));
  return [
    for (var ago = count - 1; ago >= 0; ago--)
      dayOf(sunday.subtract(Duration(days: 7 * ago))),
  ];
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "Today", or the weekday such as "Mon".
String dayLabel(String day, String today) => day == today
    ? 'Today'
    : _weekdays[DateTime.parse('${day}T00:00:00Z').weekday - 1];

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "today", or the date such as "Dec 21", for the end of a line.
String dateLabel(String day, String today) {
  if (day == today) return 'today';
  final date = DateTime.parse(day);
  return '${_months[date.month - 1]} ${date.day}';
}
