import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

const double _betweenRuns = Space.s4;
const double _withinRun = 3;

/// Didi's own message, on the right.
class DidiBubble extends StatelessWidget {
  const DidiBubble(this.text, {this.startsRun = true, super.key});

  final String text;

  /// The first of several in a row.
  final bool startsRun;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.only(top: startsRun ? _betweenRuns : _withinRun),
      child: FractionallySizedBox(
        widthFactor: 0.82,
        alignment: Alignment.centerRight,
        child: Align(
          alignment: Alignment.centerRight,
          child: _Bubble(
            color: colors.action,
            tail: Alignment.bottomRight,
            child: Text(
              text,
              semanticsLabel: 'You: $text',
              style: context.text.bodyLarge!.copyWith(color: colors.onAction),
            ),
          ),
        ),
      ),
    );
  }
}

/// A persona's message, on the left in that persona's colour.
class PersonaBubble extends StatelessWidget {
  const PersonaBubble(
    this.persona, {
    this.text,
    this.startsRun = true,
    this.endsRun = true,
    this.isTyping = false,
    this.below = const [],
    super.key,
  });

  final Persona persona;
  final String? text;

  /// The first of several in a row shows the persona's name, the last one the character.
  final bool startsRun;
  final bool endsRun;

  /// Three moving dots instead of a text.
  final bool isTyping;

  /// Choices or a card, under the text at full width.
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final PersonaBubble(:text) = this;
    final name = persona.displayName;
    return Padding(
      padding: EdgeInsets.only(top: startsRun ? _betweenRuns : _withinRun),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: Space.s2,
        children: [
          SizedBox(
            width: PersonaAvatarSize.medium.pixels,
            child: endsRun ? PersonaAvatar(persona, busy: isTyping) : null,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                if (startsRun)
                  Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: Text(
                      name,
                      style: context.text.bodySmall!.copyWith(
                        color: colors.ink(persona),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (isTyping)
                  Semantics(
                    liveRegion: true,
                    label: '$name is typing',
                    child: _Bubble(
                      color: colors.bubble(persona),
                      tail: Alignment.bottomLeft,
                      child: _Dots(colors.ink(persona)),
                    ),
                  ),
                if (text != null)
                  _Bubble(
                    color: colors.bubble(persona),
                    tail: Alignment.bottomLeft,
                    child: Text(
                      text,
                      semanticsLabel: startsRun ? null : '$name: $text',
                      style: context.text.bodyLarge,
                    ),
                  ),
                ...below,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Designer joined to look at the screen".
class JoinedLine extends StatelessWidget {
  const JoinedLine(this.persona, this.reason, {super.key});

  final Persona persona;
  final String reason;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: _betweenRuns),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: persona.displayName,
              style: TextStyle(
                color: context.colors.ink(persona),
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: ' $reason'),
          ],
        ),
        textAlign: TextAlign.center,
        style: context.text.bodySmall!.copyWith(
          color: context.colors.textMuted,
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.color, required this.tail, required this.child});

  final Color color;

  /// The corner by the speaker, which is tighter than the others.
  final Alignment tail;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const round = Radius.circular(20);
    const tight = Radius.circular(6);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: round,
          topRight: round,
          bottomLeft: tail == Alignment.bottomLeft ? tight : round,
          bottomRight: tail == Alignment.bottomRight ? tight : round,
        ),
      ),
      child: child,
    );
  }
}

/// Three dots that hop one after the other.
class _Dots extends StatefulWidget {
  const _Dots(this.color);

  final Color color;

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> with SingleTickerProviderStateMixin {
  late final _hop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _hop.value = 0;
    } else {
      _hop.repeat();
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(29, 19),
    painter: _DotsPainter(_hop, widget.color),
  );
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.hop, this.color) : super(repaint: hop);

  final Animation<double> hop;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (var dot = 0; dot < 3; dot++) {
      // Up and down again in the first 60 percent of a dot's own second.
      final moment = (hop.value - 0.14 * dot) % 1;
      final lift = (1 - (moment - 0.3).abs() / 0.3).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(3.5 + 11 * dot, size.height / 2 - 4 * lift),
        3.5,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}
