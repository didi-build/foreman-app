import 'package:foreman_app/design/fold.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/team_guide.dart';
import 'package:material_ui/material_ui.dart';

/// Everything about one member of the team, in their colour: plain words first, and what the model
/// gets word for word folded at the end.
class MemberCard extends StatelessWidget {
  const MemberCard(this.member, {required this.onClose, super.key});

  final TeamMember member;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final TeamMember(
      :persona,
      :role,
      :does,
      :caresMostAbout,
      :never,
      :limits,
      :instructions,
    ) = member;
    final colors = context.colors;
    final ink = colors.ink(persona);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.bubble(persona),
        borderRadius: Corners.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s4,
        children: [
          Tappable(
            onTap: onClose,
            expanded: true,
            child: Row(
              spacing: Space.s3,
              children: [
                PersonaAvatar(persona, size: PersonaAvatarSize.large),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        persona.displayName,
                        style: context.text.titleMedium!.copyWith(color: ink),
                      ),
                      Text(role),
                    ],
                  ),
                ),
                LineIcon(LineIcons.chevron, flipped: true, color: ink),
              ],
            ),
          ),
          _Part('What they do', _Lines(does, ink: ink)),
          if (caresMostAbout.isNotEmpty)
            _Part(
              'What they care about most',
              _Lines(caresMostAbout, ink: ink, areRanked: true),
            ),
          if (never.isNotEmpty)
            _Part('What they never do', _Lines(never, ink: ink)),
          if (limits != null)
            _Part(
              'Limits',
              Text(
                '${limits.minutes} minutes and \$${limits.usd} each time they start',
                style: context.text.labelMedium,
              ),
            ),
          Divider(height: 1, color: colors.edge(persona)),
          _Part(
            'Full instructions, word for word',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final one in instructions) _FullInstructions(one),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part(this.title, this.child);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.s1,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: context.text.bodySmall!.copyWith(
            // Quieter than the text under it, and still 4.5:1 on a persona's colour.
            color: context.colors.text.withValues(alpha: 0.75),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child,
    ],
  );
}

/// Short lines with a dot before each, or its place when the order says what comes first.
class _Lines extends StatelessWidget {
  const _Lines(this.lines, {required this.ink, this.areRanked = false});

  final List<String> lines;
  final Color ink;
  final bool areRanked;

  @override
  Widget build(BuildContext context) {
    final style = context.text.labelMedium!;
    final mark = style.copyWith(color: ink, fontWeight: FontWeight.w800);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s1,
      children: [
        for (final (index, line) in lines.indexed)
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.s2,
              children: [
                if (areRanked)
                  Text('${index + 1}', style: mark)
                else
                  ExcludeSemantics(child: Text('•', style: mark)),
                Expanded(child: Text(line, style: style)),
              ],
            ),
          ),
      ],
    );
  }
}

class _FullInstructions extends StatefulWidget {
  const _FullInstructions(this.instructions);

  final Instructions instructions;

  @override
  State<_FullInstructions> createState() => _FullInstructionsState();
}

class _FullInstructionsState extends State<_FullInstructions> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final Instructions(when: title, :text) = widget.instructions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tappable(
          onTap: () => setState(() => _open = !_open),
          expanded: _open,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: touchTarget),
            child: Row(
              spacing: Space.s2,
              children: [
                Expanded(child: Text(title, style: context.text.labelMedium)),
                LineIcon(LineIcons.chevron, flipped: _open),
              ],
            ),
          ),
        ),
        Fold(
          isOpen: _open,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Space.s3),
            decoration: BoxDecoration(
              color: context.colors.card,
              borderRadius: Corners.small,
            ),
            child: Text(text, style: context.text.bodySmall),
          ),
        ),
      ],
    );
  }
}
