import 'package:foreman_app/design/expand_card.dart';
import 'package:foreman_app/design/line_chart.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/settings_group.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/team.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// The daily reports as lines over time, with the details of the day Didi picks (Foreman's
/// ADR 0132, D-646).
class ReportsCard extends StatefulWidget {
  const ReportsCard(
    this.reports, {
    required this.waitingNow,
    required this.today,
    super.key,
  });

  /// Newest first.
  final List<DailyReport> reports;

  /// What waits for Didi at this moment. A report's own count is from its morning.
  final int waitingNow;
  final String today;

  @override
  State<ReportsCard> createState() => _ReportsCardState();
}

class _ReportsCardState extends State<ReportsCard> {
  /// The day Didi picked. Null is the newest, which stays so when a new report comes.
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final ReportsCard(:reports, :waitingNow, :today) = widget;
    final headline = switch (waitingNow) {
      0 => 'Nothing waits for you',
      1 => '1 waits for you',
      _ => '$waitingNow wait for you',
    };
    return ExpandCard(
      title: 'Daily report',
      headline: headline,
      detail: 'now, all projects',
      children: reports.isEmpty
          ? const [QuietNote('The first report comes at 6:00 AM.')]
          : _chartAndDay(context),
    );
  }

  List<Widget> _chartAndDay(BuildContext context) {
    final ReportsCard(:reports, :today) = widget;
    final byDay = {for (final report in reports) report.day: report};
    final days = daysBetween(reports.last.day, reports.first.day);
    final picked = byDay.containsKey(_picked) || days.contains(_picked)
        ? _picked!
        : reports.first.day;
    final [movedColor, waitingColor, spentColor, ...] =
        context.colors.chartColors;
    final waitColor = context.colors.text;
    ChartLine line(Color color, num? Function(DailyReport) of) => ChartLine(
      color: color,
      values: [
        for (final day in days)
          switch (byDay[day]) {
            null => null,
            final report => of(report)?.toDouble(),
          },
      ],
    );
    return [
      LineChart(
        name: 'Daily reports',
        days: [for (final day in days) shortDate(day)],
        chosen: days.indexOf(picked),
        onChoose: (index) => setState(() => _picked = days[index]),
        lines: [
          line(movedColor, (report) => report.movedForward),
          line(waitingColor, (report) => report.waitingForDidi),
          line(spentColor, (report) => report.spentUsd),
          line(waitColor, (report) => report.longestWait?.inMinutes),
        ],
      ),
      switch (byDay[picked]) {
        null => QuietNote('No report on ${shortDate(picked)}.'),
        final report => _Report(
          report,
          title: picked == today ? 'Today' : shortDate(picked),
          movedColor: movedColor,
          waitingColor: waitingColor,
          waitColor: waitColor,
          spentColor: spentColor,
        ),
      },
      const QuietNote(
        'Each line has its own scale, up to its highest day. Compare the '
        'shapes, not the heights.',
      ),
    ];
  }
}

class _Report extends StatelessWidget {
  const _Report(
    this.report, {
    required this.title,
    required this.movedColor,
    required this.waitingColor,
    required this.waitColor,
    required this.spentColor,
  });

  final DailyReport report;
  final String title;
  final Color movedColor;
  final Color waitingColor;
  final Color waitColor;
  final Color spentColor;

  @override
  Widget build(BuildContext context) {
    final DailyReport(:waitingForDidi, :blockingForDidi, :longestWait) = report;
    return SettingsGroup(
      title: '$title, 6:00 AM',
      rows: [
        ValueRow('Moved forward', '${report.movedForward}', mark: movedColor),
        ValueRow(
          'Waiting for you',
          '$waitingForDidi',
          mark: waitingColor,
          hint: switch (blockingForDidi) {
            null || 0 => null,
            1 => '1 of them holds work up',
            final blocking => '$blocking of them hold work up',
          },
        ),
        ValueRow('Spent', formatUsd(report.spentUsd), mark: spentColor),
        ValueRow('Longest wait', switch (longestWait) {
          null => 'not counted yet',
          _ when waitingForDidi == 0 => 'none',
          final wait => waitLabel(wait),
        }, mark: waitColor),
        ValueRow('Scan', report.scan),
      ],
    );
  }
}
