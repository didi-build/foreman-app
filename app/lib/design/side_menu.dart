import 'package:foreman_app/design/count_badge.dart';
import 'package:foreman_app/design/fold.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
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

  /// What a screen reader says.
  String get spoken => count == 0 ? label : '$label, $count waiting for you';
}

/// Open threads that wait for the same side.
class MenuThreads {
  const MenuThreads(this.title, this.threads);

  final String title;

  /// A row for each, which opens in place.
  final List<Widget> threads;
}

/// The menu that slides over the page. Back, Escape or a tap beside it closes it.
///
/// The projects that need Didi are tiles, and the others fold away. Settings stays at the bottom.
class SideMenu extends StatelessWidget {
  const SideMenu({
    required this.onChat,
    required this.threads,
    required this.work,
    required this.insights,
    required this.team,
    required this.settings,
    required this.projects,
    this.error,
    super.key,
  });

  final VoidCallback onChat;
  final List<MenuThreads> threads;
  final MenuItem work;
  final MenuItem insights;
  final MenuItem team;
  final MenuItem settings;
  final List<MenuItem> projects;

  /// Why Didi's last tap in the menu did nothing.
  final Widget? error;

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
                  _ChatTile(onChat: onChat),
                  const SizedBox(height: _gap),
                  _WorkTile(work, threads: threads),
                  const SizedBox(height: _gap),
                  _TileGrid(
                    tiles: [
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
            ?error,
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

const _tilePadding = EdgeInsets.symmetric(horizontal: 12, vertical: 10);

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
  });

  final VoidCallback onTap;
  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      color: context.colors.card,
      border: BorderSide(color: context.colors.line),
      corners: Corners.card,
      child: Container(
        constraints: BoxConstraints(minHeight: minHeight),
        padding: _tilePadding,
        child: child,
      ),
    );
  }
}

/// The main chat, which Didi is in while the menu is open.
class _ChatTile extends StatelessWidget {
  const _ChatTile({required this.onChat});

  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onChat,
      selected: true,
      color: context.colors.soft,
      corners: Corners.card,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          spacing: Space.s3,
          children: [
            const PersonaAvatar(Persona.foreman, size: PersonaAvatarSize.large),
            Expanded(child: Text('Chat', style: context.text.titleMedium)),
          ],
        ),
      ),
    );
  }
}

/// The Work page, and on its arrow the open threads in place.
class _WorkTile extends StatefulWidget {
  const _WorkTile(this.item, {required this.threads});

  final MenuItem item;
  final List<MenuThreads> threads;

  @override
  State<_WorkTile> createState() => _WorkTileState();
}

class _WorkTileState extends State<_WorkTile> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final _WorkTile(:item, :threads) = widget;
    final open = threads.fold(0, (sum, group) => sum + group.threads.length);
    return Material(
      color: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: Corners.card,
        side: BorderSide(color: context.colors.line),
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Tappable(
                    onTap: item.onOpen,
                    label: item.spoken,
                    corners: Corners.card,
                    child: _SectionFace(
                      item,
                      mark: const LineIcon(LineIcons.work),
                      note: open == 0 ? null : '$open open',
                    ),
                  ),
                ),
                if (threads.isNotEmpty)
                  Tappable(
                    onTap: () => setState(() => _isOpen = !_isOpen),
                    label: 'Open work',
                    expanded: _isOpen,
                    corners: Corners.card,
                    child: SizedBox(
                      width: 52,
                      child: Center(
                        child: LineIcon(
                          LineIcons.chevron,
                          flipped: _isOpen,
                          color: context.colors.textMuted,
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
                    ...group.threads,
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

/// One of the app's sections.
class _SectionTile extends StatelessWidget {
  const _SectionTile(this.item, {required this.mark});

  final MenuItem item;
  final Widget mark;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: item.onOpen,
    label: item.spoken,
    color: context.colors.card,
    border: BorderSide(color: context.colors.line),
    corners: Corners.card,
    child: _SectionFace(item, mark: mark),
  );
}

/// What a section's tile shows.
class _SectionFace extends StatelessWidget {
  const _SectionFace(this.item, {required this.mark, this.note});

  final MenuItem item;
  final Widget mark;

  /// Said after the section's name.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final MenuItem(:label, :count, :waiting) = item;
    final small = context.text.bodySmall!;
    return Container(
      constraints: const BoxConstraints(minHeight: 84),
      padding: _tilePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            spacing: Space.s2,
            children: [
              mark,
              const Spacer(),
              PersonaStack(waiting, edge: context.colors.card),
              CountBadge(count, isLarge: true),
            ],
          ),
          Wrap(
            spacing: Space.s2,
            children: [
              Text(label, style: small.copyWith(fontWeight: FontWeight.w700)),
              if (note case final note?)
                Text(
                  note,
                  style: small.copyWith(color: context.colors.textMuted),
                ),
            ],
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
