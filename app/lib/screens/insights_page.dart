import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/cost_overview.dart';
import 'package:foreman_app/screens/model_tests_card.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/reports_card.dart';
import 'package:foreman_app/screens/servers_card.dart';
import 'package:foreman_app/screens/team_card.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

/// What everything costs, how the team and the servers do, and the daily report (Foreman's
/// ADR 0132). Each card is told by a persona and opens in place.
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
              if (team?.modelTests case final tests?) ModelTestsCard(tests),
              if (usage != null && usage.servers.isNotEmpty) ServersCard(usage),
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
