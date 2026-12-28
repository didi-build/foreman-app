import 'package:foreman_app/design/side_menu.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every section of the app, every project and every open thread, from the main chat.
class AppMenu extends StatelessWidget {
  const AppMenu(this.workspace, {super.key});

  final Workspace workspace;

  List<Persona> _personasOn(Work work) => work.need == null
      ? [statusOf(work, paused: isPaused(workspace, work)).persona]
      : personasWaiting(work);

  @override
  Widget build(BuildContext context) {
    final close = Scaffold.of(context).closeDrawer;
    VoidCallback open(String path) => () {
      close();
      context.go(path);
    };
    MenuItem dashboard(String label, [String? projectId]) {
      final works = needingDidi(workspace, projectId);
      return MenuItem(
        label,
        count: works.length,
        waiting: {for (final work in works) ...personasWaiting(work)}.toList(),
        onOpen: open(Paths.dashboard(projectId)),
      );
    }

    return SideMenu(
      onChat: close,
      threads: [
        for (final work in openThreads(workspace))
          MenuThread(
            work.title,
            personas: _personasOn(work),
            needsDidi: work.need != null,
            onOpen: open(Paths.thread(work.id)),
          ),
      ],
      dashboard: dashboard('Dashboard'),
      insights: MenuItem('Insights', onOpen: open(Paths.insights)),
      settings: MenuItem('Settings', onOpen: open(Paths.settings)),
      projects: [
        for (final Project(:id, :name) in workspace.projects)
          dashboard(name, id),
      ],
    );
  }
}
