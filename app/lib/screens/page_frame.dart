import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/page_header.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/app_menu.dart';
import 'package:foreman_app/screens/app_page.dart';
import 'package:foreman_app/screens/error_line.dart';
import 'package:foreman_app/screens/go_back.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// The space around what a page holds.
const pagePadding = EdgeInsets.fromLTRB(Space.s4, 14, Space.s4, Space.s6);

/// A page under its header.
class PageFrame extends StatelessWidget {
  /// A section of the app, which the menu opens and which opens the menu.
  const PageFrame.section({
    required this.title,
    required Workspace this.workspace,
    required this.body,
    this.error,
    super.key,
  }) : subtitle = null,
       otherwise = Paths.chat;

  /// A page that another one opens, with a way back.
  const PageFrame.within({
    required this.title,
    required this.body,
    required this.otherwise,
    this.subtitle,
    this.error,
    super.key,
  }) : workspace = null;

  final String title;
  final String? subtitle;
  final Widget body;
  final String? error;

  /// What the menu shows, or null for a page with a way back.
  final Workspace? workspace;

  /// Where back goes when the app was opened on this page.
  final String otherwise;

  @override
  Widget build(BuildContext context) {
    final workspace = this.workspace;
    return AppPage(
      menu: workspace == null ? null : AppMenu(workspace),
      body: Column(
        children: [
          Builder(
            builder: (context) => PageHeader(
              title: title,
              subtitle: subtitle,
              start: workspace == null
                  ? HeaderAction(
                      icon: LineIcons.back,
                      label: 'Back',
                      onTap: () => goBack(context, otherwise: otherwise),
                    )
                  : openMenu(context, workspace),
            ),
          ),
          if (error case final error?) ErrorLine(error),
          Expanded(child: body),
        ],
      ),
    );
  }
}
