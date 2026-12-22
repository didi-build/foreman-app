import 'package:foreman_app/design/view_choice.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

/// "All projects", then one button per project.
class ProjectFilter extends StatelessWidget {
  const ProjectFilter(
    this.workspace, {
    required this.projectId,
    required this.onFilter,
    this.showsNeeds = false,
    super.key,
  });

  final Workspace workspace;

  /// Null for every project.
  final String? projectId;
  final ValueChanged<String?> onFilter;

  /// Shows how many things wait for Didi in each project.
  final bool showsNeeds;

  @override
  Widget build(BuildContext context) {
    return FilterRow<String?>(
      label: 'Project',
      options: [
        const ViewOption(null, 'All projects'),
        for (final Project(:id, :name) in workspace.projects)
          ViewOption(
            id,
            name,
            count: showsNeeds ? needingDidi(workspace, id).length : 0,
          ),
      ],
      value: projectId,
      onChanged: onFilter,
    );
  }
}
