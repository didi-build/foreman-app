import 'package:foreman_app/design/empty_card.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/view_choice.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/project_filter.dart';
import 'package:foreman_app/screens/undo_pill.dart';
import 'package:foreman_app/screens/work_actions.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// Pieces of work as cards, in every project or in one.
class WorksPage extends StatelessWidget {
  /// Only what waits for Didi.
  const WorksPage.needsMe({
    required this.workspace,
    required this.projectId,
    required this.actions,
    required this.onFilter,
    this.error,
    super.key,
  }) : _title = 'Needs me',
       _body = _NeedsMe.new;

  /// Everything, by how far it is.
  const WorksPage.plans({
    required this.workspace,
    required this.projectId,
    required this.actions,
    required this.onFilter,
    this.error,
    super.key,
  }) : _title = 'Plans',
       _body = _Plans.new;

  final Workspace workspace;

  /// Null for every project.
  final String? projectId;
  final WorkActions actions;
  final ValueChanged<String?> onFilter;
  final String? error;
  final String _title;
  final Widget Function(List<Work> works, _CardOf card) _body;

  @override
  Widget build(BuildContext context) {
    return PageFrame.section(
      title: _title,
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
            child: _body([
              for (final work in workspace.works)
                if (projectId == null || work.projectId == projectId) work,
            ], _card),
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
  );
}

typedef _CardOf = Widget Function(Work work);

const _belowFilter = EdgeInsets.fromLTRB(
  Space.s4,
  Space.s3,
  Space.s4,
  undoPillRoom,
);

typedef _Group = ({String title, List<Work> works});

/// Works by how far they are, what needs Didi first, without the groups that are empty.
List<_Group> _groups(List<Work> works) {
  List<Work> among(Set<WorkStage> stages) {
    final inStage = works.where(
      (work) => work.closed == null && stages.contains(work.stage),
    );
    return [
      ...inStage.where((work) => work.need != null),
      ...inStage.where((work) => work.need == null),
    ];
  }

  return [
    (title: 'Proposed', works: among({WorkStage.planning, WorkStage.ready})),
    (title: 'Active', works: among({WorkStage.building})),
    (title: _done, works: among({WorkStage.done})),
    (
      title: _closed,
      works: works.where((work) => work.closed != null).toList(),
    ),
  ].where((group) => group.works.isNotEmpty).toList();
}

const _done = 'Done';
const _closed = 'Closed';

enum _View { list, board }

class _Plans extends StatefulWidget {
  const _Plans(this.works, this.card);

  final List<Work> works;
  final _CardOf card;

  @override
  State<_Plans> createState() => _PlansState();
}

class _PlansState extends State<_Plans> {
  _View _view = _View.list;

  @override
  Widget build(BuildContext context) {
    final _Plans(:works, :card) = widget;
    if (works.isEmpty) {
      return ListView(
        padding: _belowFilter,
        children: const [
          EmptyCard(
            title: 'No plans yet',
            text: 'Tell Foreman an idea in the chat, and its plan shows here.',
          ),
        ],
      );
    }
    final groups = _groups(works);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.s4, Space.s3, Space.s4, 0),
          child: TabSwitch(
            label: 'View',
            options: const [
              ViewOption(_View.list, 'List'),
              ViewOption(_View.board, 'Board'),
            ],
            value: _view,
            onChanged: (view) => setState(() => _view = view),
          ),
        ),
        Expanded(
          child: switch (_view) {
            _View.list => _List(groups, card),
            _View.board => _Board(groups, card),
          },
        ),
      ],
    );
  }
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

/// One group under the other. What is over stays folded until Didi opens it.
class _List extends StatefulWidget {
  const _List(this.groups, this.card);

  final List<_Group> groups;
  final _CardOf card;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  /// The groups that start folded and that Didi opened.
  final _unfolded = <String>{};

  static bool _folds(String title) => title == _done || title == _closed;

  void _toggle(String title) => setState(() {
    if (!_unfolded.remove(title)) _unfolded.add(title);
  });

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final (:title, :works) in widget.groups) ...[
        if (_folds(title))
          Tappable(
            onTap: () => _toggle(title),
            expanded: _unfolded.contains(title),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: touchTarget),
              child: Row(
                children: [
                  Expanded(child: _GroupTitle('$title ${works.length}')),
                  LineIcon(
                    LineIcons.chevron,
                    flipped: _unfolded.contains(title),
                    color: context.colors.textMuted,
                  ),
                ],
              ),
            ),
          )
        else
          _GroupTitle('$title ${works.length}'),
        if (!_folds(title) || _unfolded.contains(title))
          ...works.map(widget.card),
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
  const _Board(this.groups, this.card);

  final List<_Group> groups;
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
    return PageView(
      controller: _columns,
      padEnds: false,
      allowImplicitScrolling: true,
      children: [
        for (final (:title, :works) in widget.groups)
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
