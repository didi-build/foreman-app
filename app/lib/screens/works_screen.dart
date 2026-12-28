import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/screens/undo_pill.dart';
import 'package:foreman_app/screens/work_actions.dart';
import 'package:foreman_app/screens/works_page.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum WorksSection {
  needsMe(Paths.needsMe),
  plans(Paths.plans);

  const WorksSection(this.path);

  /// Its address, for every project or for one.
  final String Function([String? projectId]) path;
}

/// Connects "Needs me" and "Plans" to the client and to the other screens.
class WorksScreen extends StatefulWidget {
  const WorksScreen({
    required this.section,
    required this.workspace,
    required this.projectId,
    required this.client,
    required this.openPage,
    super.key,
  });

  final WorksSection section;
  final Workspace workspace;
  final String? projectId;
  final ForemanClient client;
  final Future<void> Function(Uri page) openPage;

  @override
  State<WorksScreen> createState() => _WorksScreenState();
}

class _WorksScreenState extends State<WorksScreen> with RunsCommands {
  /// The plan has left the page or moved to its end. In a chat its card stays where it is, so
  /// "Reopen" there is enough.
  void _offerUndo(String workId) {
    if (!mounted) return;
    final client = widget.client;
    showUndoPill(context, 'Plan closed', undo: () => client.reopenPlan(workId));
  }

  @override
  Widget build(BuildContext context) {
    final page = switch (widget.section) {
      WorksSection.needsMe => WorksPage.needsMe,
      WorksSection.plans => WorksPage.plans,
    };
    return page(
      workspace: widget.workspace,
      projectId: widget.projectId,
      error: commandError,
      actions: WorkActions.through(
        widget.client,
        run: run,
        openPage: widget.openPage,
        // On top, so going back from the thread returns here.
        openThread: (workId) => context.push(Paths.thread(workId)),
      ).afterClosing(_offerUndo),
      onFilter: (projectId) => context.go(widget.section.path(projectId)),
    );
  }
}
