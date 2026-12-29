import 'dart:math' as math;

import 'package:foreman_app/design/amount_section.dart';
import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/carousel.dart';
import 'package:foreman_app/design/chart_legend.dart';
import 'package:foreman_app/design/line_chart.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/told_card.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/sentences.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// How busy the servers are and what runs on each (Foreman's ADR 0132, D-639, D-649), told by
/// Platform.
class ServersCard extends StatelessWidget {
  const ServersCard(this.usage, {super.key});

  final Usage usage;

  @override
  Widget build(BuildContext context) {
    final Usage(:servers, :serverUse) = usage;
    final chartColors = context.colors.chartColors;
    // The servers that were measured, each with the same colour in every graph.
    final measured = [
      for (final (index, server) in servers.indexed)
        if (serverUse[server.id] case final steps? when steps.isNotEmpty)
          (
            server: server,
            steps: steps,
            color: chartColors[index % chartColors.length],
          ),
    ];
    return ToldCard(
      persona: Persona.platform,
      sentence: serversSentence(usage),
      preview: measured.isEmpty
          ? Text([for (final server in servers) server.name].join('\n'))
          : _MemoryPreview(measured),
      details: [
        // The servers' own slides are far taller, so they are a carousel of their own.
        if (measured.isNotEmpty)
          Carousel(
            label: 'Graphs of the servers',
            slides: [
              Slide('Memory', _Memory(measured)),
              Slide('Idle time', _IdleTime(measured)),
            ],
          ),
        Carousel(
          label: 'Each server',
          slides: [
            for (final server in servers) Slide(server.name, _Server(server)),
          ],
        ),
        QuietNote(
          measured.isEmpty
              ? 'Prices are list prices, before tax. Memory in use and idle '
                    'time are not read yet.'
              : 'Read every morning at 6:00 AM. The price of a server is its '
                    'list price, before tax.',
        ),
      ],
    );
  }
}

typedef _Measured = ({Server server, List<ServerStep> steps, Color color});

/// Every time that a server was measured at, oldest first, and the memory in use on each server.
({List<DateTime> times, List<ChartLine> lines}) _memoryOf(
  List<_Measured> measured,
) {
  final byServer = [
    for (final (server: _, :steps, :color) in measured)
      (color: color, used: {for (final step in steps) step.at: step.memoryGb}),
  ];
  final times = {for (final one in byServer) ...one.used.keys}.toList()..sort();
  return (
    times: times,
    lines: [
      for (final (:color, :used) in byServer)
        ChartLine(color: color, values: [for (final time in times) used[time]]),
    ],
  );
}

/// "Platform" for "Platform server", where the card has said that these are servers.
String _shortName(Server server) => server.name.replaceFirst(' server', '');

class _MemoryPreview extends StatelessWidget {
  const _MemoryPreview(this.measured);

  final List<_Measured> measured;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.s3,
    children: [
      MiniLineChart(name: 'Memory in use', lines: _memoryOf(measured).lines),
      ChartLegend([
        for (final (:server, :steps, :color) in measured)
          (
            label:
                '${_shortName(server)} ${steps.last.memoryGb.toStringAsFixed(1)} GB',
            color: color,
          ),
      ]),
    ],
  );
}

/// The memory in use over the last days, with the amounts of the hours Didi picks.
class _Memory extends StatefulWidget {
  const _Memory(this.measured);

  final List<_Measured> measured;

  @override
  State<_Memory> createState() => _MemoryState();
}

class _MemoryState extends State<_Memory> {
  /// The hours Didi picked. Null is the newest.
  DateTime? _picked;

  @override
  Widget build(BuildContext context) {
    final measured = widget.measured;
    final (:times, :lines) = _memoryOf(measured);
    final picked = times.contains(_picked) ? _picked! : times.last;
    final at = times.indexOf(picked);
    final full = measured
        .map((one) => one.server.memoryGb)
        .reduce(math.max)
        .toDouble();
    // The fullest server at that time leads.
    final (:used, :server) = [
      for (final (index, one) in measured.indexed)
        (used: lines[index].values[at] ?? 0, server: one.server),
    ].reduce((a, b) => b.used > a.used ? b : a);
    return AmountSection(
      title: 'Memory',
      headline: '${used.toStringAsFixed(1)} of ${server.memoryGb} GB',
      detail: server.name,
      children: [
        LineChart(
          name: 'Memory in use',
          days: [for (final time in times) shortHour(time)],
          chosen: at,
          onChoose: (index) => setState(() => _picked = times[index]),
          top: (value: full, label: '${full.round()} GB'),
          lines: lines,
        ),
        BarList(full: full, [
          for (final (index, one) in measured.indexed)
            Bar(
              label: one.server.name,
              value: lines[index].values[at] ?? 0,
              text: switch (lines[index].values[at]) {
                null => 'no number',
                final used => '${used.toStringAsFixed(1)} GB',
              },
              color: one.color,
            ),
        ]),
        QuietNote(
          [
            'Highest in these days:',
            for (final one in measured) _peakOf(one),
          ].join('\n'),
        ),
      ],
    );
  }

  /// When a server's memory was fullest, such as "Agents server 59%, Dec 15, 5 AM".
  static String _peakOf(_Measured one) {
    final (:server, :steps, color: _) = one;
    final peak = steps.reduce((a, b) => b.memoryGb > a.memoryGb ? b : a);
    final share = (100 * peak.memoryGb / server.memoryGb).round();
    return '${server.name} $share%, ${shortHour(peak.at)}';
  }
}

class _IdleTime extends StatelessWidget {
  const _IdleTime(this.measured);

  final List<_Measured> measured;

  @override
  Widget build(BuildContext context) {
    double idleOf(_Measured one) => averageIdle(one.steps);
    String percent(double share) => '${(100 * share).round()}%';
    final most = measured.reduce((a, b) => idleOf(b) > idleOf(a) ? b : a);
    final first = measured
        .map((one) => one.steps.first.at)
        .reduce((a, b) => b.isBefore(a) ? b : a);
    return AmountSection(
      title: 'Idle time',
      headline: percent(idleOf(most)),
      detail: '${most.server.name}, since ${shortDate(localDayOf(first))}',
      children: [
        BarList(full: 1, [
          for (final one in measured)
            Bar(
              label: one.server.name,
              value: idleOf(one),
              text: percent(idleOf(one)),
              color: one.color,
            ),
        ]),
        const QuietNote('Idle means the processor had nothing to do.'),
      ],
    );
  }
}

class _Server extends StatelessWidget {
  const _Server(this.server);

  final Server server;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.textMuted;
    final Server(
      :name,
      :detail,
      :cpus,
      :memoryGb,
      :diskGb,
      :region,
      :usdPerMonth,
      :runs,
    ) = server;
    return AmountSection(
      title: name,
      headline: formatUsd(usdPerMonth),
      detail: 'a month',
      children: [
        Text(detail),
        Wrap(
          spacing: Space.s6,
          runSpacing: Space.s2,
          children: [
            _Spec('$cpus', cpus == 1 ? 'core' : 'cores'),
            _Spec('$memoryGb GB', 'memory'),
            _Spec('$diskGb GB', 'disk'),
            _Spec(region, 'region'),
          ],
        ),
        Text(
          'What runs on it',
          style: context.text.labelLarge!.copyWith(color: muted),
        ),
        for (final ServerPart(:name, :detail) in runs)
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(name),
                Text(
                  detail,
                  style: context.text.bodySmall!.copyWith(color: muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One part of a server's size, such as "4 GB" of memory.
class _Spec extends StatelessWidget {
  const _Spec(this.amount, this.of);

  final String amount;
  final String of;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(amount, style: context.text.labelLarge),
        Text(
          of,
          style: context.text.bodySmall!.copyWith(
            color: context.colors.textMuted,
          ),
        ),
      ],
    ),
  );
}
