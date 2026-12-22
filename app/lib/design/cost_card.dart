import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// What this week cost, in total and per project.
class CostCard extends StatelessWidget {
  const CostCard({required this.costs, required this.projects, super.key});

  final List<CostEntry> costs;
  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    final byProject = costBy(costs, (entry) => entry.projectId, [
      for (final project in projects) project.id,
    ]);
    final heading = context.text.titleMedium;
    return SurfaceCard(
      children: [
        MergeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text('This week', style: heading)),
              Text(formatUsd(totalCost(costs)), style: heading),
            ],
          ),
        ),
        BarList([
          for (final (index, project) in projects.indexed)
            Bar(
              label: project.name,
              value: byProject[index].usd,
              text: formatUsd(byProject[index].usd),
            ),
        ]),
      ],
    );
  }
}
