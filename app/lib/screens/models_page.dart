import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/usage_cards.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// The graphs of what the models use, behind "Models" in the overview of costs.
class ModelsPage extends StatelessWidget {
  const ModelsPage(this.usage, {required this.today, super.key});

  final Usage usage;
  final String today;

  @override
  Widget build(BuildContext context) => PageFrame.within(
    title: 'Models',
    otherwise: Paths.insights,
    body: ListView(
      padding: pagePadding,
      children: [UsageCards(usage, today: today)],
    ),
  );
}
