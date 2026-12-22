import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/page_header.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/error_line.dart';
import 'package:foreman_app/screens/go_back.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:material_ui/material_ui.dart';

/// The space around what a page holds.
const pagePadding = EdgeInsets.fromLTRB(Space.s4, 14, Space.s4, Space.s6);

/// A page under a header with a way back.
class PageFrame extends StatelessWidget {
  const PageFrame({
    required this.title,
    required this.body,
    this.subtitle,
    this.error,
    this.end,
    this.otherwise = Paths.chat,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final String? error;
  final HeaderAction? end;

  /// Where back goes when the app was opened on this page.
  final String otherwise;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: title,
            subtitle: subtitle,
            start: HeaderAction(
              icon: LineIcons.back,
              label: 'Back',
              onTap: () => goBack(context, otherwise: otherwise),
            ),
            end: end,
          ),
          if (error case final error?) ErrorLine(error),
          Expanded(child: body),
        ],
      ),
    );
  }
}
