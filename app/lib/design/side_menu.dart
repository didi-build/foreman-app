import 'package:foreman_app/design/count_badge.dart';
import 'package:foreman_app/design/fold.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/sliding_text.dart';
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
}

class MenuThread {
  const MenuThread(
    this.title, {
    required this.personas,
    required this.needsDidi,
    required this.onOpen,
  });

  final String title;

  /// Everyone who waits for Didi there, or who is on it now when nobody does.
  final List<Persona> personas;
  final bool needsDidi;
  final VoidCallback onOpen;
}

/// The menu that slides over the main chat. Back, Escape or a tap beside it closes it.
///
/// The projects that need Didi are tiles, and the others fold away. Settings stays at the bottom.
class SideMenu extends StatelessWidget {
  const SideMenu({
    required this.onChat,
    required this.threads,
    required this.dashboard,
    required this.insights,
    required this.settings,
    required this.projects,
    super.key,
  });

  final VoidCallback onChat;
  final List<MenuThread> threads;
  final MenuItem dashboard;
  final MenuItem insights;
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
                    firstColumn: 3,
                    secondColumn: 2,
                    tiles: [
                      _SectionTile(dashboard, icon: LineIcons.dashboard),
                      _SectionTile(insights, icon: LineIcons.insights),
                    ],
                  ),
                  const _ProjectsHeading(),
                  if (needing.isNotEmpty)
                    _TileGrid(
                      tiles: [
                        for (final project in needing) _NeedingTile(project),
                      ],
                    ),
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

/// Two tiles to a row, both as tall as the taller one. One alone takes the row, and so does each
/// tile when Didi's text is too large for two.
class _TileGrid extends StatelessWidget {
  const _TileGrid({
    required this.tiles,
    this.firstColumn = 1,
    this.secondColumn = 1,
  });

  final List<Widget> tiles;

  /// The columns' shares of the width.
  final int firstColumn;
  final int secondColumn;

  static const double _largestTextForTwo = 1.3;

  @override
  Widget build(BuildContext context) {
    final textScale =
        MediaQuery.textScalerOf(context).scale(FontSizes.body) / FontSizes.body;
    final columns = textScale > _largestTextForTwo ? 1 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        for (var index = 0; index < tiles.length; index += columns)
          if (columns == 1 || index + 1 == tiles.length)
            tiles[index]
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  Expanded(flex: firstColumn, child: tiles[index]),
                  Expanded(flex: secondColumn, child: tiles[index + 1]),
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
  final List<MenuThread> threads;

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
                                  switch (threads.length) {
                                    0 => 'No open threads',
                                    1 => '1 open thread',
                                    final count => '$count open threads',
                                  },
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
                children: [for (final thread in threads) _ThreadRow(thread)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow(this.thread);

  final MenuThread thread;

  @override
  Widget build(BuildContext context) {
    final MenuThread(:title, :personas, :needsDidi, :onOpen) = thread;
    return Tappable(
      onTap: onOpen,
      label: 'Open thread: $title${needsDidi ? ', needs you' : ''}',
      child: Container(
        constraints: const BoxConstraints(minHeight: touchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          spacing: 10,
          children: [
            PersonaStack(personas, edge: context.colors.soft),
            Expanded(child: SlidingText(title)),
            if (needsDidi)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: context.colors.action,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile(this.item, {required this.icon});

  final MenuItem item;
  final LineIcons icon;

  @override
  Widget build(BuildContext context) {
    final MenuItem(:label, :onOpen, :count, :waiting) = item;
    return _Tile(
      onTap: onOpen,
      minHeight: 92,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: PersonaAvatarSize.small.pixels,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                LineIcon(icon),
                PersonaStack(
                  waiting.take(2).toList(),
                  edge: context.colors.card,
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(child: Text(label, style: context.text.labelLarge)),
              CountBadge(count, isLarge: true),
            ],
          ),
        ],
      ),
    );
  }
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
