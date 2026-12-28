import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/update_notice.dart';
import 'package:material_ui/material_ui.dart';

/// What every page stands on. The update pill floats over the page and under its menu, so an open
/// menu keeps all of its controls.
class AppPage extends StatelessWidget {
  const AppPage({required this.body, this.menu, super.key});

  final Widget body;

  /// Opens from the side.
  final Widget? menu;

  @override
  Widget build(BuildContext context) => Scaffold(
    drawer: menu,
    drawerScrimColor: ForemanColors.scrim,
    body: Stack(
      children: [
        Positioned.fill(child: body),
        const Positioned(top: 0, left: 0, right: 0, child: UpdateNotice()),
      ],
    ),
  );
}
