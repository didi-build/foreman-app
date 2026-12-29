import 'package:foreman_app/design/count_badge.dart';
import 'package:foreman_app/design/fold.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/sliding_text.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

/// A section or a project.
class MenuItem {
  const MenuItem(
    this.label, {
    required this.onOpen,
    this.count = 0,
    this.waiting = const [],
  });

  final String label;
  final VoidCallback onOpen;

  /// How many things there wait for Didi.
  final int count;

  /// Whose work waits for Didi there, each persona once.
  final List<Persona> waiting;
}

/// Open threads that wait for the same side.
class MenuThreads {
  const MenuThreads(this.title, {required this.turn, required this.threads});

  final String title;
  final Turn turn;
  final List<MenuThread> threads;
}

class MenuThread {
  const MenuThread(
    this.title, {
    required this.detail,
    required this.personas,
    required this.onOpen,
    this.progress,
  });

  final String title;

  /// What it waits for, or how far it is.
  final String detail;

  /// Everyone who waits for Didi there, or who is on it now when nobody does.
  final List<Persona> personas;

  /// 0 to 1, or null when it is not being built.
  final double? progress;
  final VoidCallback onOpen;
}

/// The menu that slides over the page. Back, Escape or a tap beside it closes it.
///
/// The projects that need Didi are tiles, and the others fold away. Settings stays at the bottom.
class SideMenu extends StatelessWidget {
  const SideMenu({
    required this.onChat,
    required this.threads,
    required this.needsMe,
    required this.plans,
    required this.insights,
    required this.team,
    required this.settings,
    required this.projects,
    super.key,
  });

  final VoidCallback onChat;
  final List<MenuThreads> threads;
  final MenuItem needsMe;
  final MenuItem plans;
  final MenuItem insights;
  final MenuItem team;
  final MenuItem settings;
  final List<MenuItem> projects;

  @override
  Widget build(BuildContext context) {
    final needing = projects.where((project) => project.count > 0).toList();
    final quiet = projects.where((project) => project.count == 0).toList();
    return FractionallySizedBox(
      widthFactor: 0.82,
      alignment: Alignment.centerLeft,
      child: Drawer(
        width: double.infinity,
        backgroundColor: context.colors.page,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(18)),
        ),
        semanticLabel: 'Menu',
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Space.s3,
                  14,
                  Space.s3,
                  Space.s2,
                ),
                children: [
                  _ChatTile(onChat: onChat, threads: threads),
                  const SizedBox(height: _gap),
                  _TileGrid(
                    tiles: [
                      _SectionTile(
                        needsMe,
                        mark: const LineIcon(LineIcons.needsMe),
                      ),
                      _SectionTile(
                        plans,
                        mark: const LineIcon(LineIcons.plans),
                      ),
                      _SectionTile(
                        insights,
                        mark: const LineIcon(LineIcons.insights),
                      ),
                      _SectionTile(team, mark: const _TeamFaces()),
                    ],
                  ),
                  if (needing.isEmpty)
                    const SizedBox(height: _gap)
                  else ...[
                    const _ProjectsHeading(),
                    _TileGrid(
                      tiles: [
                        for (final project in needing) _NeedingTile(project),
                      ],
                    ),
                  ],
                  if (quiet.isNotEmpty)
                    _QuietProjects(quiet, areAll: needing.isEmpty),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.s3, 0, Space.s3, 14),
              child: _SettingsRow(settings),
            ),
          ],
        ),
      ),
    );
  }
}

const double _gap = Space.s2;

/// Tiles in rows, each row as tall as its tallest. A last row with fewer tiles shares the width
/// among them, and each tile takes a whole row when Didi's text is large.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});

  final List<Widget> tiles;

  static const double _largestTextForColumns = 1.3;

  @override
  Widget build(BuildContext context) {
    final textScale =
        MediaQuery.textScalerOf(context).scale(FontSizes.body) / FontSizes.body;
    final perRow = textScale > _largestTextForColumns ? 1 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        for (var start = 0; start < tiles.length; start += perRow)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                for (final tile in tiles.skip(start).take(perRow))
                  Expanded(child: tile),
              ],
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.onTap,
    required this.minHeight,
    required this.child,
    this.label,
  });

  final VoidCallback onTap;
  final double minHeight;
  final Widget child;

  /// What a screen reader says instead of the text inside.
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      color: context.colors.card,
      border: BorderSide(color: context.colors.line),
      corners: Corners.card,
      child: Container(
        constraints: BoxConstraints(minHeight: minHeight),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: child,
      ),
    );
  }
}

/// The main chat, which Didi is in while the menu is open, and its open threads.
class _ChatTile extends StatefulWidget {
  const _ChatTile({required this.onChat, required this.threads});

  final VoidCallback onChat;
  final List<MenuThreads> threads;

  /// "2 wait for you, 5 open".
  String get _summary {
    int count(Iterable<MenuThreads> groups) =>
        groups.fold(0, (sum, group) => sum + group.threads.length);
    final open = count(threads);
    final waiting = count(threads.where((group) => group.turn == Turn.didi));
    if (open == 0) return 'No open threads';
    if (waiting == 0) return open == 1 ? '1 open thread' : '$open open threads';
    return '$waiting ${waiting == 1 ? 'waits' : 'wait'} for you, $open open';
  }

  @override
  State<_ChatTile> createState() => _ChatTileState();
}

class _ChatTileState extends State<_ChatTile> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final _ChatTile(:onChat, :threads) = widget;
    final muted = context.colors.textMuted;
    return Material(
      color: context.colors.soft,
      borderRadius: Corners.card,
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Tappable(
                    onTap: onChat,
                    selected: true,
                    corners: Corners.card,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 0, 10),
                      child: Row(
                        spacing: Space.s3,
                        children: [
                          const PersonaAvatar(
                            Persona.foreman,
                            size: PersonaAvatarSize.large,
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Chat', style: context.text.titleMedium),
                                Text(
                                  widget._summary,
                                  style: context.text.bodySmall!.copyWith(
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (threads.isNotEmpty)
                  Tappable(
                    onTap: () => setState(() => _isOpen = !_isOpen),
                    label: 'Open threads',
                    expanded: _isOpen,
                    corners: Corners.card,
                    child: SizedBox(
                      width: 52,
                      child: Center(
                        child: LineIcon(
                          LineIcons.chevron,
                          flipped: _isOpen,
                          color: muted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Fold(
            isOpen: _isOpen,
            child: Padding(
              padding: const EdgeInsets.only(bottom: Space.s2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final group in threads) ...[
                    _ThreadsHeading(group),
                    for (final thread in group.threads)
                      _ThreadRow(thread, turn: group.turn),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThreadsHeading extends StatelessWidget {
  const _ThreadsHeading(this.group);

  final MenuThreads group;

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodySmall!.copyWith(
      color: context.colors.textMuted,
      fontWeight: FontWeight.w700,
    );
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, Space.s2, 14, 0),
        child: Row(
          children: [
            Expanded(child: Text(group.title, style: style)),
            Text('${group.threads.length}', style: style),
          ],
        ),
      ),
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow(this.thread, {required this.turn});

  final MenuThread thread;
  final Turn turn;

  @override
  Widget build(BuildContext context) {
    final MenuThread(:title, :detail, :personas, :progress, :onOpen) = thread;
    final needsYou = turn == Turn.didi ? ', needs you' : '';
    return Tappable(
      onTap: onOpen,
      label: 'Open thread: $title$needsYou. $detail',
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        child: Row(
          spacing: 10,
          children: [
            PersonaStack(personas, edge: context.colors.soft),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SlidingText(title),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelSmall!.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 18,
              child: Center(child: _TurnMark(turn, progress: progress)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A dot when it waits for Didi, a ring while the team is on it, a barred circle when other work
/// comes first, and a pause when nobody is on it.
/// Decorative: the row says the same in words.
class _TurnMark extends StatelessWidget {
  const _TurnMark(this.turn, {required this.progress});

  final Turn turn;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return switch (turn) {
      Turn.didi => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: colors.action, shape: BoxShape.circle),
      ),
      Turn.team => SizedBox.square(
        dimension: 15,
        child: CircularProgressIndicator(
          value: progress ?? 0,
          strokeWidth: 2.5,
          color: colors.textMuted,
          backgroundColor: colors.line,
        ),
      ),
      Turn.otherWork => LineIcon(
        LineIcons.blocked,
        size: 17,
        color: colors.textMuted,
      ),
      Turn.nobody => LineIcon(
        LineIcons.pause,
        size: 16,
        color: colors.textMuted,
      ),
    };
  }
}

/// One of the app's sections, three to a row.
class _SectionTile extends StatelessWidget {
  const _SectionTile(this.item, {required this.mark});

  final MenuItem item;
  final Widget mark;

  @override
  Widget build(BuildContext context) {
    final MenuItem(:label, :onOpen, :count) = item;
    return _Tile(
      onTap: onOpen,
      label: count == 0 ? label : '$label, $count waiting for you',
      minHeight: 84,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [mark, CountBadge(count, isLarge: true)],
          ),
          Text(
            label,
            style: context.text.bodySmall!.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Everyone who does the work. Foreman is on the Chat tile.
class _TeamFaces extends StatelessWidget {
  const _TeamFaces();

  @override
  Widget build(BuildContext context) => PersonaStack(
    const [
      Persona.product,
      Persona.designer,
      Persona.developer,
      Persona.quality,
      Persona.platform,
    ],
    edge: context.colors.card,
    size: PersonaAvatarSize.tiny,
    overlap: 8,
  );
}

class _ProjectsHeading extends StatelessWidget {
  const _ProjectsHeading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, Space.s4, 14, 6),
        child: Text(
          'Projects',
          style: context.text.bodySmall!.copyWith(
            color: context.colors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// A project that needs Didi.
class _NeedingTile extends StatelessWidget {
  const _NeedingTile(this.project);

  final MenuItem project;

  @override
  Widget build(BuildContext context) {
    final MenuItem(:label, :onOpen, :count, :waiting) = project;
    return _Tile(
      onTap: onOpen,
      minHeight: 64,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: context.text.labelLarge),
          Row(
            spacing: Space.s1,
            children: [
              Expanded(
                child: Text(
                  count == 1 ? '1 needs you' : '$count need you',
                  style: context.text.bodySmall!.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ),
              PersonaStack(
                waiting.take(2).toList(),
                edge: context.colors.card,
                size: PersonaAvatarSize.tiny,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The projects where nothing waits for Didi, folded until Didi opens them.
class _QuietProjects extends StatefulWidget {
  const _QuietProjects(this.projects, {required this.areAll});

  final List<MenuItem> projects;

  /// Whether no other project is shown above these.
  final bool areAll;

  @override
  State<_QuietProjects> createState() => _QuietProjectsState();
}

class _QuietProjectsState extends State<_QuietProjects> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final _QuietProjects(:projects, :areAll) = widget;
    final muted = context.colors.textMuted;
    final count = projects.length;
    return Column(
      children: [
        Tappable(
          onTap: () => setState(() => _isOpen = !_isOpen),
          expanded: _isOpen,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '$count ${areAll ? '' : 'quiet '}'
                    '${count == 1 ? 'project' : 'projects'}',
                    style: context.text.labelMedium!.copyWith(color: muted),
                  ),
                ),
                LineIcon(LineIcons.chevron, flipped: _isOpen, color: muted),
              ],
            ),
          ),
        ),
        Fold(
          isOpen: _isOpen,
          child: _TileGrid(
            tiles: [
              for (final MenuItem(:label, :onOpen) in projects)
                _Tile(
                  onTap: onOpen,
                  minHeight: touchTarget,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    heightFactor: 1,
                    child: Text(label, style: context.text.bodyLarge),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow(this.item);

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: item.onOpen,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          spacing: 14,
          children: [
            const LineIcon(LineIcons.settings),
            Expanded(child: Text(item.label, style: context.text.bodyLarge)),
          ],
        ),
      ),
    );
  }
}
