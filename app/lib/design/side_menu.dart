import 'package:foreman_app/design/count_badge.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

class MenuItem {
  const MenuItem(
    this.label, {
    required this.onOpen,
    this.count = 0,
    this.isCurrent = false,
  });

  final String label;
  final VoidCallback onOpen;

  /// How many things there wait for Didi.
  final int count;
  final bool isCurrent;
}

/// The menu that slides over the main chat. Back, Escape or a tap beside it closes it.
class SideMenu extends StatelessWidget {
  const SideMenu({required this.sections, required this.projects, super.key});

  final List<MenuItem> sections;
  final List<MenuItem> projects;

  @override
  Widget build(BuildContext context) {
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
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.s3,
            vertical: 14,
          ),
          children: [
            for (final item in sections) _MenuButton(item),
            Semantics(
              header: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, Space.s4, 14, Space.s1),
                child: Text(
                  'Projects',
                  style: context.text.bodySmall!.copyWith(
                    color: context.colors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            for (final item in projects) _MenuButton(item),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton(this.item);

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final MenuItem(:label, :onOpen, :count, :isCurrent) = item;
    return Tappable(
      onTap: onOpen,
      selected: isCurrent,
      color: isCurrent ? context.colors.soft : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: isCurrent
                    ? context.text.labelLarge
                    : context.text.bodyLarge,
              ),
            ),
            CountBadge(count, isLarge: true),
          ],
        ),
      ),
    );
  }
}
