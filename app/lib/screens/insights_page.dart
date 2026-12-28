import 'package:foreman_app/design/amount_card.dart';
import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/expand_card.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/settings_group.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/cost_overview.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/team.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What everything costs, the way into Team Insights, and the daily report (Foreman's ADR 0132).
class InsightsPage extends StatelessWidget {
  const InsightsPage(this.workspace, {super.key});

  final Workspace workspace;

  @override
  Widget build(BuildContext context) {
    final Workspace(
      :costs,
      :projectsWithCosts,
      :reports,
      :today,
      :usage,
      :team,
    ) = workspace;
    return PageFrame.section(
      title: 'Insights',
      workspace: workspace,
      body: ListView(
        padding: pagePadding,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.s3,
            children: [
              if (usage != null) CostOverview(usage, today: today),
              AmountCard(
                title: 'Costs by project',
                headline: formatUsd(totalCost(costs)),
                detail: 'this week',
                children: [
                  BarList([
                    for (final (:label, :usd) in costByProject(
                      costs,
                      projectsWithCosts,
                    ))
                      Bar(label: label, value: usd, text: formatUsd(usd)),
                  ]),
                  const QuietNote(
                    'The agents and the chat. Hosting is shared by all.',
                  ),
                ],
              ),
              if (team != null) _TeamCard(team),
              _ReportsCard(reports, today: today),
              const QuietNote('Scans come next.'),
            ],
          ),
        ],
      ),
    );
  }
}

/// The short answer of Team Insights, which opens it.
class _TeamCard extends StatelessWidget {
  const _TeamCard(this.team);

  final Team team;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.textMuted;
    return SurfaceCard(
      children: [
        Tappable(
          onTap: () => context.push(Paths.teamInsights),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.s1,
                  children: [
                    Text('Team Insights', style: context.text.titleMedium),
                    Text(
                      teamVerdict(team).answer,
                      style: context.text.headlineSmall,
                    ),
                    Text(
                      'Is the team set up well?',
                      style: context.text.bodySmall!.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              LineIcon(LineIcons.forward, color: muted),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReportsCard extends StatelessWidget {
  const _ReportsCard(this.reports, {required this.today});

  final List<DailyReport> reports;
  final String today;

  static String _headline(DailyReport report) =>
      switch (report.waitingForDidi) {
        0 => '${report.movedForward} moved forward',
        1 => '1 waits for you',
        final waiting => '$waiting wait for you',
      };

  @override
  Widget build(BuildContext context) {
    final latest = reports.firstOrNull;
    return ExpandCard(
      title: 'Daily report',
      headline: latest == null ? 'None yet' : _headline(latest),
      detail: latest == null
          ? ''
          : '${dayLabel(latest.day, today)}, all projects',
      children: [for (final report in reports) _Report(report, today: today)],
    );
  }
}

class _Report extends StatelessWidget {
  const _Report(this.report, {required this.today});

  final DailyReport report;
  final String today;

  @override
  Widget build(BuildContext context) {
    final DailyReport(:waitingForDidi, :blockingForDidi, :longestWait) = report;
    return SettingsGroup(
      title: '${dayLabel(report.day, today)}, 6:00 AM',
      rows: [
        ValueRow('Moved forward', '${report.movedForward}'),
        ValueRow(
          'Waiting for you',
          '$waitingForDidi',
          hint: switch (blockingForDidi) {
            null || 0 => null,
            1 => '1 of them holds work up',
            final blocking => '$blocking of them hold work up',
          },
        ),
        if (longestWait != null && waitingForDidi > 0)
          ValueRow('Longest wait', waitLabel(longestWait)),
        ValueRow('Spent', formatUsd(report.spentUsd)),
        ValueRow('Scan', report.scan),
      ],
    );
  }
}
