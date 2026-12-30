import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/screens/work_actions.dart';
import 'package:foreman_app/screens/works_page.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/health.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Connects the Work page to the client and to the other screens.
class WorksScreen extends StatefulWidget {
  const WorksScreen({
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
  State<WorksScreen> createState() => _WorksScreenState();
}

class _WorksScreenState extends State<WorksScreen> with RunsCommands {
  /// Didi's own words in the main chat, as a suggestion there would be.
  Future<void> _askToFix(HealthProblem problem) async {
    final wasSent = await run(
      widget.client.sendMessage(mainChat, problem.request),
    );
    if (wasSent && mounted) context.go(Paths.chat);
  }

  @override
  Widget build(BuildContext context) {
    return WorksPage(
      workspace: widget.workspace,
      projectId: widget.projectId,
      error: commandError,
      actions: WorkActions.through(
        widget.client,
        run: run,
        openPage: widget.openPage,
        // On top, so going back from the thread returns here.
        openThread: (workId) => context.push(Paths.thread(workId)),
      ).offeringUndo(context, widget.client),
      onFilter: (projectId) => context.go(Paths.work(projectId)),
      openPage: (page) => run(widget.openPage(page)),
      onFix: _askToFix,
    );
  }
}
