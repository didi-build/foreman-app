import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/page_header.dart';
import 'package:foreman_app/design/side_menu.dart';
import 'package:foreman_app/design/work_card.dart';
import 'package:foreman_app/screens/client_scope.dart';
import 'package:foreman_app/screens/error_line.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/screens/work_actions.dart';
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
class AppMenu extends StatefulWidget {
  const AppMenu(this.workspace, {super.key});

  final Workspace workspace;

  @override
  State<AppMenu> createState() => _AppMenuState();
}

class _AppMenuState extends State<AppMenu> with RunsCommands {
  @override
  Widget build(BuildContext context) {
    final workspace = widget.workspace;
    final close = Scaffold.of(context).closeDrawer;
    void open(String path) {
      close();
      context.go(path);
    }

    final ClientScope(:client, :openPage) = ClientScope.of(context);
    final actions = WorkActions.through(
      client,
      run: run,
      openPage: openPage,
      openThread: (workId) => open(Paths.thread(workId)),
    );

    MenuThreads? threads(String title, Turn turn) {
      final works = [
        for (final work in openThreads(workspace))
          if (turnOf(work, paused: isPaused(workspace, work)) == turn) work,
      ];
      return works.isEmpty
          ? null
          : MenuThreads(
              title,
              turn: turn,
              threads: [
                for (final Work(:id) in works)
                  WorkCardFor(
                    id,
                    key: ValueKey(id),
                    workspace: workspace,
                    actions: actions,
                    look: WorkCardLook.brief,
                  ),
              ],
            );
    }

    return SideMenu(
      onChat: () => open(Paths.chat),
      threads: [
        ?threads('Waiting for you', Turn.didi),
        ?threads('The team is on it', Turn.team),
        ?threads('Blocked', Turn.otherWork),
        ?threads('Not moving now', Turn.nobody),
      ],
      work: MenuItem(
        'Work',
        count: needingDidi(workspace).length,
        waiting: everyoneWaiting(workspace),
        onOpen: () => open(Paths.work()),
      ),
      insights: MenuItem('Insights', onOpen: () => open(Paths.insights)),
      settings: MenuItem('Settings', onOpen: () => open(Paths.settings)),
      projects: [
        for (final Project(:id, :name) in workspace.projects)
          MenuItem(
            name,
            count: needingDidi(workspace, id).length,
            waiting: everyoneWaiting(workspace, id),
            onOpen: () => open(Paths.work(id)),
          ),
      ],
      error: switch (commandError) {
        null => null,
        final error => ErrorLine(error),
      },
    );
  }
}
