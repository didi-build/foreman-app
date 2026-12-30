import 'package:foreman_app/design/empty_card.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/work_card.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/project_filter.dart';
import 'package:foreman_app/screens/project_health.dart';
import 'package:foreman_app/screens/undo_pill.dart';
import 'package:foreman_app/screens/work_actions.dart';
import 'package:foreman_app/workspace/health.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// Every plan once, in every project or in one: what needs Didi first, then by how far it is.
class WorksPage extends StatelessWidget {
  const WorksPage({
    required this.workspace,
    required this.projectId,
    required this.actions,
    required this.onFilter,
    required this.openPage,
    required this.onFix,
    this.error,
    super.key,
  });

  final Workspace workspace;

  /// Null for every project.
  final String? projectId;
  final WorkActions actions;
  final ValueChanged<String?> onFilter;

  /// Opens a page outside the app.
  final ValueChanged<Uri> openPage;
  final ValueChanged<HealthProblem> onFix;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final works = [
      for (final work in workspace.works)
        if (projectId == null || work.projectId == projectId) work,
    ];
    return PageFrame.section(
      title: 'Work',
      workspace: workspace,
      error: error,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: Space.s3),
            child: ProjectFilter(
              workspace,
              projectId: projectId,
              showsNeeds: true,
              onFilter: onFilter,
            ),
          ),
          Expanded(
            child: _List(
              _groupsOf(works),
              _card,
              // Keeps what is open in one project out of the next.
              top: ProjectHealth(
                key: ValueKey(projectId),
                workspace.projects,
                projectId: projectId,
                onProject: onFilter,
                openPage: openPage,
                onFix: onFix,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(Work work) => WorkCardFor(
    work.id,
    key: ValueKey(work.id),
    workspace: workspace,
    actions: actions,
    look: WorkCardLook.row,
  );
}

const _belowFilter = EdgeInsets.fromLTRB(
  Space.s4,
  Space.s3,
  Space.s4,
  undoPillRoom,
);

enum _Group {
  needsYou('Needs you'),
  proposed('Proposed', hint: 'Still being planned'),
  active('Active', hint: 'You said "Build it"'),
  done('Done', folds: true),
  closed('Closed', folds: true);

  const _Group(this.title, {this.hint, this.folds = false});

  final String title;
  final String? hint;

  /// What is over stays folded until Didi opens it.
  final bool folds;

  static _Group of(Work work) => switch (work) {
    Work(closed: _?) => closed,
    Work(need: _?) => needsYou,
    Work(stage: WorkStage.planning || WorkStage.ready) => proposed,
    Work(stage: WorkStage.building) => active,
    Work(stage: WorkStage.done) => done,
  };
}

/// Without the groups that are empty.
Map<_Group, List<Work>> _groupsOf(List<Work> works) => {
  for (final group in _Group.values)
    if (works.where((work) => _Group.of(work) == group).toList()
        case final inGroup when inGroup.isNotEmpty)
      group: inGroup,
};

/// One group under the other.
class _List extends StatefulWidget {
  const _List(this.groups, this.card, {required this.top});

  final Map<_Group, List<Work>> groups;
  final Widget Function(Work work) card;

  /// Above the groups.
  final Widget top;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  /// The groups that start folded and that Didi opened.
  final _unfolded = <_Group>{};

  void _toggle(_Group group) => setState(() {
    if (!_unfolded.remove(group)) _unfolded.add(group);
  });

  @override
  Widget build(BuildContext context) {
    final rows = [
      widget.top,
      if (widget.groups.isEmpty)
        const EmptyCard(
          title: 'No plans yet',
          text: 'Tell Foreman an idea in the chat, and its plan shows here.',
        ),
      for (final MapEntry(key: group, value: works)
          in widget.groups.entries) ...[
        if (group.folds)
          Tappable(
            onTap: () => _toggle(group),
            expanded: _unfolded.contains(group),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: touchTarget),
              child: Row(
                children: [
                  Expanded(child: _GroupTitle(group, works.length)),
                  LineIcon(
                    LineIcons.chevron,
                    flipped: _unfolded.contains(group),
                    color: context.colors.textMuted,
                  ),
                ],
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: Space.s2),
            child: _GroupTitle(group, works.length),
          ),
        if (!group.folds || _unfolded.contains(group))
          ...works.map(widget.card),
      ],
    ];
    return ListView.separated(
      padding: _belowFilter,
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: Space.s2),
      itemBuilder: (_, index) => rows[index],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.group, this.count);

  final _Group group;
  final int count;

  @override
  Widget build(BuildContext context) {
    final _Group(:title, :hint) = group;
    final muted = context.text.bodySmall!.copyWith(
      color: context.colors.textMuted,
    );
    return Semantics(
      header: true,
      child: Row(
        spacing: Space.s2,
        children: [
          Text.rich(
            TextSpan(
              text: title,
              style: context.text.labelLarge,
              children: [TextSpan(text: ' $count', style: muted)],
            ),
          ),
          if (hint != null)
            Expanded(
              child: Text(hint, textAlign: TextAlign.end, style: muted),
            ),
        ],
      ),
    );
  }
}
