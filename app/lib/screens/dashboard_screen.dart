import 'package:foreman_app/screens/dashboard_page.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/screens/work_actions.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Connects the dashboard to the client and to the other screens.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.workspace,
    required this.projectId,
    required this.client,
    required this.openPage,
    super.key,
  });

  final Workspace workspace;
  final String? projectId;
  final ForemanClient client;
  final Future<void> Function(Uri page) openPage;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with RunsCommands {
  @override
  Widget build(BuildContext context) {
    return DashboardPage(
      workspace: widget.workspace,
      projectId: widget.projectId,
      error: commandError,
      actions: WorkActions.through(
        widget.client,
        run: run,
        openPage: widget.openPage,
        // On top, so going back from the thread returns here.
        openThread: (workId) => context.push(Paths.thread(workId)),
      ),
      onFilter: (projectId) => context.go(Paths.dashboard(projectId)),
      onOpenSettings: () => context.push(switch (widget.projectId) {
        null => Paths.settings,
        final projectId => Paths.projectSettings(projectId),
      }),
    );
  }
}
