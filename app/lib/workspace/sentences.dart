import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';

// What the team says at the top of each card in Insights.

/// Everything that costs money, in three parts.
typedef CostParts = ({double servers, double models, double other});

CostParts costParts(Usage usage) {
  double sum(Iterable<FixedBill> bills) =>
      bills.fold(0, (total, bill) => total + bill.usdPerMonth);
  return (
    servers: sum(usage.bills.where((bill) => bill.id == digitalOcean)),
    models: usage.models.fold(0, (total, use) => total + use.usd),
    other: sum(usage.bills.where((bill) => bill.id != digitalOcean)),
  );
}

/// "You spent $101.84 in 30 days, half of it on servers."
String costSentence(Usage usage) {
  final (:servers, :models, :other) = costParts(usage);
  final total = servers + models + other;
  if (total == 0) return 'You spent nothing in $usageDays days.';
  final (largest, name) = servers >= models
      ? (servers, 'servers')
      : (models, 'models');
  final share = largest / total;
  final where = usage.bills.isEmpty
      ? ' on models'
      : share > 0.55
      ? ', most of it on $name'
      : share >= 0.45
      ? ', half of it on $name'
      : '';
  // List prices stand in for the real bill until it is read.
  final about = usage.bills.isEmpty || usage.hostingBill != null
      ? ''
      : 'about ';
  return 'You spent $about${formatUsd(total)} in $usageDays days$where.';
}

/// "The servers are idle 9 hours out of 10.", or how many there are when nothing was measured.
String serversSentence(Usage usage) {
  final Usage(:servers, :serverUse) = usage;
  final idle = [
    for (final server in servers)
      if (serverUse[server.id] case final steps? when steps.isNotEmpty)
        averageIdle(steps),
  ];
  final count = servers.length;
  if (idle.isEmpty) {
    return count == 1
        ? '1 server runs Foreman.'
        : '$count servers run Foreman.';
  }
  final hours = (10 * idle.reduce((a, b) => a + b) / idle.length).round();
  final who = idle.length == 1 ? 'The server is' : 'The servers are';
  return switch (hours) {
    0 => '$who busy almost all the time.',
    1 => '$who idle 1 hour out of 10.',
    10 => '$who idle almost all the time.',
    _ => '$who idle $hours hours out of 10.',
  };
}

/// The share of the time that a server had nothing to do.
double averageIdle(List<ServerStep> steps) =>
    steps.fold<double>(0, (sum, step) => sum + step.idle) / steps.length;

String waitingSentence(int waiting) => switch (waiting) {
  0 => 'Nothing waits for you.',
  1 => '1 thing waits for you.',
  _ => '$waiting things wait for you.',
};
