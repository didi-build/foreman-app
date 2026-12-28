import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/cost_overview.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/reports_card.dart';
import 'package:foreman_app/screens/team_card.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

/// What everything costs, how the team does, and the daily report (Foreman's ADR 0132). Each card
/// opens in place.
class InsightsPage extends StatelessWidget {
  const InsightsPage(this.workspace, {super.key});

  final Workspace workspace;

  @override
  Widget build(BuildContext context) {
    final Workspace(:projectsWithUse, :reports, :today, :usage, :team) =
        workspace;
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
              if (usage != null)
                CostOverview(usage, projects: projectsWithUse, today: today),
              if (team != null) TeamCard(team),
              ReportsCard(
                reports,
                waitingNow: needingDidi(workspace).length,
                today: today,
              ),
              const QuietNote('Scans come next.'),
            ],
          ),
        ],
      ),
    );
  }
}
