import 'package:foreman_app/design/side_menu.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every section of the app and every project, from the main chat.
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
    return SideMenu(
      sections: [
        MenuItem('Chat', isCurrent: true, onOpen: close),
        MenuItem(
          'Dashboard',
          count: needingDidi(workspace).length,
          onOpen: open(Paths.dashboard()),
        ),
        MenuItem('Insights', onOpen: open(Paths.insights)),
        MenuItem('Settings', onOpen: open(Paths.settings)),
      ],
      projects: [
        for (final Project(:id, :name) in workspace.projects)
          MenuItem(
            name,
            count: needingDidi(workspace, id).length,
            onOpen: open(Paths.dashboard(id)),
          ),
      ],
    );
  }
}
