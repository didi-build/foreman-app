import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/expand_card.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/settings_group.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/view_choice.dart';
import 'package:foreman_app/screens/cost_overview.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/project_filter.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// What everything costs, then the team's costs and the daily report. Scans and model tests
/// follow (Foreman's ADR 0125).
class InsightsPage extends StatefulWidget {
  const InsightsPage(this.workspace, {super.key});

  final Workspace workspace;

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  String? _projectId;

  @override
  Widget build(BuildContext context) {
    final Workspace(:reports, :today, :projectsWithCosts, :usage) =
        widget.workspace;
    final costs = [
      for (final entry in widget.workspace.costs)
        if (_projectId == null || entry.projectId == _projectId) entry,
    ];
    final latest = reports.firstOrNull;
    return PageFrame.section(
      title: 'Insights',
      workspace: widget.workspace,
      body: ListView(
        padding: const EdgeInsets.only(top: 14, bottom: Space.s6),
        children: [
          if (usage != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.s4,
                0,
                Space.s4,
                Space.s4,
              ),
              child: CostOverview(usage, today: today),
            ),
          ProjectFilter(
            widget.workspace,
            projectId: _projectId,
            onFilter: (projectId) => setState(() => _projectId = projectId),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.s4, Space.s3, Space.s4, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.s3,
              children: [
                ExpandCard(
                  title: 'Team costs',
                  headline: formatUsd(totalCost(costs)),
                  detail: 'this week',
                  children: [
                    _CostDetails(
                      costs,
                      projects: projectsWithCosts,
                      today: today,
                    ),
                    const QuietNote(
                      'Counts the work of the team. Hosting is in All costs.',
                    ),
                  ],
                ),
                ExpandCard(
                  title: 'Daily report',
                  headline: latest == null
                      ? 'None yet'
                      : '${latest.movedForward} moved forward',
                  detail: latest == null
                      ? ''
                      : '${dayLabel(latest.day, today)}, all projects',
                  children: [
                    for (final report in reports) _Report(report, today: today),
                  ],
                ),
                const QuietNote('Scans and model tests come next.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _CostView { day, persona, project }

class _CostDetails extends StatefulWidget {
  const _CostDetails(this.costs, {required this.projects, required this.today});

  final List<CostEntry> costs;
  final List<Project> projects;
  final String today;

  @override
  State<_CostDetails> createState() => _CostDetailsState();
}

class _CostDetailsState extends State<_CostDetails> {
  _CostView _view = _CostView.day;

  static Bar _bar(String label, double usd, [Persona? persona]) =>
      Bar(label: label, value: usd, text: formatUsd(usd), persona: persona);

  List<Bar> get _bars {
    final _CostDetails(:costs, :projects, :today) = widget;
    return switch (_view) {
      _CostView.day => [
        for (final (:key, :usd) in costBy(
          costs,
          (entry) => entry.day,
          weekEnding(today),
        ))
          _bar(dayLabel(key, today), usd),
      ],
      _CostView.persona => [
        for (final (:key, :usd) in costBy(
          costs,
          (entry) => entry.persona,
          Persona.values,
        )..sort((a, b) => b.usd.compareTo(a.usd)))
          if (usd > 0) _bar(key.displayName, usd, key),
      ],
      _CostView.project => [
        for (final (:label, :usd) in costByProject(costs, projects))
          _bar(label, usd),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 14,
      children: [
        TabSwitch(
          label: 'Show costs',
          options: const [
            ViewOption(_CostView.day, 'By day'),
            ViewOption(_CostView.persona, 'By persona'),
            ViewOption(_CostView.project, 'By project'),
          ],
          value: _view,
          onChanged: (view) => setState(() => _view = view),
        ),
        BarList(_bars),
      ],
    );
  }
}

class _Report extends StatelessWidget {
  const _Report(this.report, {required this.today});

  final DailyReport report;
  final String today;

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      title: '${dayLabel(report.day, today)}, 6:00 AM',
      rows: [
        ValueRow('Moved forward', '${report.movedForward}'),
        ValueRow('Waiting for you', '${report.waitingForDidi}'),
        ValueRow('Spent', formatUsd(report.spentUsd)),
        ValueRow('Scan', report.scan),
      ],
    );
  }
}
