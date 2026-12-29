import 'package:foreman_app/design/line_chart.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/settings_group.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/told_card.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/sentences.dart';
import 'package:foreman_app/workspace/team.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';
import 'package:material_ui/material_ui.dart';

/// The daily reports as lines over time, with the details of the day Didi picks (Foreman's
/// ADR 0132, D-646), told by Product.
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
    const none = QuietNote('The first report comes at 6:00 AM.');
    return ToldCard(
      persona: Persona.product,
      sentence: waitingSentence(waitingNow),
      preview: switch (reports.firstOrNull) {
        null => none,
        final newest => _Newest(newest, title: _titleOf(newest.day, today)),
      },
      details: reports.isEmpty ? const [none] : _chartAndDay(context),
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
          title: _titleOf(picked, today),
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

/// "Today, 6:00 AM", when a day's report was made.
String _titleOf(String day, String today) =>
    '${day == today ? 'Today' : shortDate(day)}, 6:00 AM';

/// "2 days", or why there is no longest wait.
String _waitOf(DailyReport report) => switch (report.longestWait) {
  null => 'not counted yet',
  _ when report.waitingForDidi == 0 => 'none',
  final wait => waitLabel(wait),
};

/// The newest report in three numbers.
class _Newest extends StatelessWidget {
  const _Newest(this.report, {required this.title});

  final DailyReport report;
  final String title;

  @override
  Widget build(BuildContext context) {
    final quiet = context.text.bodySmall!.copyWith(
      color: context.colors.textMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s1,
      children: [
        Text(title, style: quiet),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: Space.s4,
          runSpacing: Space.s2,
          children: [
            for (final (amount, label) in [
              ('${report.movedForward}', 'moved forward'),
              (formatUsd(report.spentUsd), 'spent'),
              if (report.longestWait != null) (_waitOf(report), 'longest wait'),
            ])
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(amount, style: context.text.titleMedium),
                    Text(label, style: quiet),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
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
    final DailyReport(:waitingForDidi, :blockingForDidi) = report;
    return SettingsGroup(
      title: title,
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
        ValueRow('Longest wait', _waitOf(report), mark: waitColor),
        ValueRow('Scan', report.scan),
      ],
    );
  }
}
