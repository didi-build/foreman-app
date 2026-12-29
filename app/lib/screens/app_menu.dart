import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/page_header.dart';
import 'package:foreman_app/design/side_menu.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The button that opens the menu, on every page that the menu itself opens.
HeaderAction openMenu(BuildContext context, Workspace workspace) =>
    HeaderAction(
      icon: LineIcons.menu,
      label: 'Menu',
      count: needingDidi(workspace).length,
      onTap: Scaffold.of(context).openDrawer,
    );

/// Every section of the app, every project and every open thread.
class AppMenu extends StatelessWidget {
  const AppMenu(this.workspace, {super.key});

  final Workspace workspace;

  @override
  Widget build(BuildContext context) {
    final close = Scaffold.of(context).closeDrawer;
    VoidCallback open(String path) => () {
      close();
      context.go(path);
    };

    MenuThread thread(Work work) {
      final status = statusOf(work, paused: isPaused(workspace, work));
      return MenuThread(
        work.title,
        detail: _withHeldUp(
          _detailOf(work, status),
          heldUpBy(workspace, work).length,
        ),
        personas: work.need == null ? [status.persona] : personasWaiting(work),
        progress: status.progress,
        onOpen: open(Paths.thread(work.id)),
      );
    }

    MenuThreads? threads(String title, Turn turn) {
      final works = [
        for (final work in openThreads(workspace))
          if (turnOf(work, paused: isPaused(workspace, work)) == turn) work,
      ];
      return works.isEmpty
          ? null
          : MenuThreads(title, turn: turn, threads: works.map(thread).toList());
    }

    return SideMenu(
      onChat: open(Paths.chat),
      threads: [
        ?threads('Waiting for you', Turn.didi),
        ?threads('The team is on it', Turn.team),
        ?threads('Blocked', Turn.otherWork),
        ?threads('Not moving now', Turn.nobody),
      ],
      needsMe: MenuItem(
        'Needs me',
        count: needingDidi(workspace).length,
        onOpen: open(Paths.needsMe()),
      ),
      plans: MenuItem('Plans', onOpen: open(Paths.plans())),
      insights: MenuItem('Insights', onOpen: open(Paths.insights)),
      team: MenuItem('Team', onOpen: open(Paths.team)),
      settings: MenuItem('Settings', onOpen: open(Paths.settings)),
      projects: [
        for (final Project(:id, :name) in workspace.projects)
          MenuItem(
            name,
            count: needingDidi(workspace, id).length,
            waiting: _waitingIn(id),
            onOpen: open(Paths.plans(id)),
          ),
      ],
    );
  }

  List<Persona> _waitingIn(String projectId) => {
    for (final work in needingDidi(workspace, projectId))
      ...personasWaiting(work),
  }.toList();

  /// What other plans wait for is worth knowing before the thread is opened.
  String _withHeldUp(String detail, int plans) => switch (plans) {
    0 => detail,
    1 => 'Holds up 1 plan. $detail',
    _ => 'Holds up $plans plans. $detail',
  };

  String _detailOf(Work work, WorkStatus status) => switch (work.need) {
    OpenRequests(requests: [_]) => '1 answer needed',
    OpenRequests(:final requests) => '${requests.length} answers needed',
    null when status.active && status.progress != null => status.phase,
    _ => status.text,
  };
}
