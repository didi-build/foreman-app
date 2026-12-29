import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// What a persona has to say, in one sentence, with a small graph under it. It opens in place, and
/// the details take the place of the small graph. A subject that no persona looks after yet has its
/// [title] instead of a character.
class ToldCard extends StatefulWidget {
  const ToldCard({
    required this.sentence,
    required this.preview,
    required this.details,
    this.persona,
    this.title,
    super.key,
  }) : assert((persona == null) != (title == null), 'One of them tells it');

  final Persona? persona;
  final String? title;

  /// The one thing to know without opening it, in the persona's words.
  final String sentence;
  final Widget preview;
  final List<Widget> details;

  @override
  State<ToldCard> createState() => _ToldCardState();
}

class _ToldCardState extends State<ToldCard> {
  bool _open = false;

  void _toggle() => setState(() => _open = !_open);

  @override
  Widget build(BuildContext context) {
    final ToldCard(:persona, :title, :sentence, :preview, :details) = widget;
    final colors = context.colors;
    final ink = persona == null ? colors.textMuted : colors.ink(persona);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: persona == null ? colors.soft : colors.bubble(persona),
        borderRadius: Corners.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s3,
        children: [
          Tappable(
            onTap: _toggle,
            expanded: _open,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.s3,
              children: [
                if (persona != null)
                  PersonaAvatar(persona, size: PersonaAvatarSize.large),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              persona?.displayName ?? title!,
                              style: context.text.bodySmall!.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          LineIcon(
                            LineIcons.chevron,
                            flipped: _open,
                            color: ink,
                          ),
                        ],
                      ),
                      Text(
                        sentence,
                        style: context.text.titleMedium!.copyWith(height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: Corners.small,
            ),
            child: AnimatedSize(
              duration: Motion.quick,
              curve: Motion.ease,
              alignment: Alignment.topCenter,
              child: _open
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14,
                      children: details,
                    )
                  // The sentence above is the control a screen reader opens. A tap here helps a
                  // finger.
                  : GestureDetector(
                      excludeFromSemantics: true,
                      behavior: HitTestBehavior.opaque,
                      onTap: _toggle,
                      child: SizedBox(width: double.infinity, child: preview),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
