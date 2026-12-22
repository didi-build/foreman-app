import 'package:foreman_app/design/empty_card.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/page_header.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/view_choice.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/project_filter.dart';
import 'package:foreman_app/screens/work_actions.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

enum _View { needsMe, list, board }

/// Every piece of work: what needs Didi, a list, or a board.
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    required this.workspace,
    required this.projectId,
    required this.actions,
    required this.onFilter,
    required this.onOpenSettings,
    this.error,
    super.key,
  });

  final Workspace workspace;

  /// Null for every project.
  final String? projectId;
  final WorkActions actions;
  final ValueChanged<String?> onFilter;
  final VoidCallback onOpenSettings;
  final String? error;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  /// It opens on what needs Didi, or on the list for one project.
  late _View _view = widget.projectId == null ? _View.needsMe : _View.list;

  @override
  Widget build(BuildContext context) {
    final DashboardPage(:workspace, :projectId, :error) = widget;
    final works = workspace.works
        .where((work) => projectId == null || work.projectId == projectId)
        .toList();
    return PageFrame(
      title: 'Dashboard',
      error: error,
      end: HeaderAction(
        icon: LineIcons.settings,
        label: projectId == null ? 'Settings' : 'Project settings',
        onTap: widget.onOpenSettings,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.s4,
              14,
              Space.s4,
              Space.s3,
            ),
            child: TabSwitch(
              label: 'View',
              options: [
                ViewOption(
                  _View.needsMe,
                  'Needs me',
                  count: needingDidi(workspace, projectId).length,
                ),
                const ViewOption(_View.list, 'List'),
                const ViewOption(_View.board, 'Board'),
              ],
              value: _view,
              onChanged: (view) => setState(() => _view = view),
            ),
          ),
          ProjectFilter(
            workspace,
            projectId: projectId,
            showsNeeds: true,
            onFilter: widget.onFilter,
          ),
          Expanded(
            child: switch (_view) {
              _View.needsMe => _NeedsMe(works, _card),
              _View.list => _List(works, _card),
              _View.board => _Board(works, _card),
            },
          ),
        ],
      ),
    );
  }

  Widget _card(Work work) => WorkCardFor(
    work.id,
    key: ValueKey(work.id),
    workspace: widget.workspace,
    actions: widget.actions,
  );
}

typedef _CardOf = Widget Function(Work work);

const _belowFilter = EdgeInsets.fromLTRB(
  Space.s4,
  Space.s3,
  Space.s4,
  Space.s6,
);

/// Works by what they are in, without the groups that are empty.
List<({String title, List<Work> works})> _groups(List<Work> works) {
  List<Work> idle(bool Function(WorkStage) isIn) => [
    for (final work in works)
      if (work.need == null && isIn(work.stage)) work,
  ];
  return [
    (
      title: 'Needs me',
      works: [
        for (final work in works)
          if (work.need != null) work,
      ],
    ),
    (
      title: 'Planning',
      works: idle(
        (stage) => stage == WorkStage.planning || stage == WorkStage.ready,
      ),
    ),
    (title: 'Building', works: idle((stage) => stage == WorkStage.building)),
    (title: 'Done', works: idle((stage) => stage == WorkStage.done)),
  ].where((group) => group.works.isNotEmpty).toList();
}

class _NeedsMe extends StatelessWidget {
  const _NeedsMe(this.works, this.card);

  final List<Work> works;
  final _CardOf card;

  @override
  Widget build(BuildContext context) {
    final waiting = works.where((work) => work.need != null).toList();
    if (waiting.isEmpty) {
      return ListView(
        padding: _belowFilter,
        children: const [
          EmptyCard(
            title: 'Nothing needs you',
            text: 'When something does, it shows here and in the chat.',
          ),
        ],
      );
    }
    return ListView.separated(
      padding: _belowFilter,
      itemCount: waiting.length,
      separatorBuilder: (_, _) => const SizedBox(height: Space.s3),
      itemBuilder: (_, index) => card(waiting[index]),
    );
  }
}

class _List extends StatelessWidget {
  const _List(this.works, this.card);

  final List<Work> works;
  final _CardOf card;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final (:title, :works) in _groups(works)) ...[
        _GroupTitle(title),
        for (final work in works) card(work),
      ],
    ];
    return ListView.separated(
      padding: _belowFilter,
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: Space.s3),
      itemBuilder: (_, index) => rows[index],
    );
  }
}

/// One column per group, the next one peeking in. Each column scrolls by itself.
class _Board extends StatefulWidget {
  const _Board(this.works, this.card);

  final List<Work> works;
  final _CardOf card;

  @override
  State<_Board> createState() => _BoardState();
}

class _BoardState extends State<_Board> {
  final _columns = PageController(viewportFraction: 0.84);

  @override
  void dispose() {
    _columns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = _groups(widget.works);
    return PageView(
      controller: _columns,
      padEnds: false,
      allowImplicitScrolling: true,
      children: [
        for (final (:title, :works) in groups)
          Padding(
            key: ValueKey(title),
            padding: const EdgeInsets.fromLTRB(Space.s4, Space.s3, 0, Space.s4),
            child: Material(
              color: context.colors.soft,
              borderRadius: Corners.card,
              clipBehavior: Clip.antiAlias,
              child: ListView.separated(
                primary: false,
                padding: const EdgeInsets.all(Space.s3),
                itemCount: works.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: Space.s2),
                itemBuilder: (_, index) => index == 0
                    ? _GroupTitle('$title ${works.length}')
                    : widget.card(works[index - 1]),
              ),
            ),
          ),
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: context.text.labelMedium!.copyWith(
          color: context.colors.textMuted,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
