import 'dart:math' as math;

import 'package:foreman_app/design/persona_artwork.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// A persona's character, which breathes and blinks, and moves faster while [busy].
///
/// Decorative: the persona's name is always in the text beside it, so a screen reader skips it.
class PersonaAvatar extends StatefulWidget {
  const PersonaAvatar(
    this.persona, {
    this.size = PersonaAvatarSize.medium,
    this.busy = false,
    super.key,
  });

  final Persona persona;
  final PersonaAvatarSize size;
  final bool busy;

  @override
  State<PersonaAvatar> createState() => _PersonaAvatarState();
}

enum PersonaAvatarSize {
  tiny(22),
  small(29),
  medium(36),
  asking(44),
  large(52);

  const PersonaAvatarSize(this.pixels);

  final double pixels;
}

class _PersonaAvatarState extends State<PersonaAvatar>
    with TickerProviderStateMixin {
  static const _calm = Duration(milliseconds: 3400);
  static const _busy = Duration(milliseconds: 800);

  late final _breath = AnimationController(vsync: this);
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(PersonaAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.busy != widget.busy) _run();
  }

  void _run() {
    _breath.duration = widget.busy ? _busy : _calm;
    if (MediaQuery.disableAnimationsOf(context)) {
      _breath.value = 0;
      _blink.value = 0;
    } else {
      _breath.repeat();
      _blink.repeat();
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size.pixels),
        painter: _CharacterPainter(
          personaArtwork[widget.persona]!,
          _breath,
          _blink,
        ),
      ),
    );
  }
}

/// The characters of everyone in a thread, overlapping. Each after the first gets an edge in
/// [edge], the colour behind the stack.
class PersonaStack extends StatelessWidget {
  const PersonaStack(
    this.personas, {
    required this.edge,
    this.size = PersonaAvatarSize.small,
    this.overlap = 11,
    super.key,
  });

  final List<Persona> personas;
  final Color edge;
  final PersonaAvatarSize size;

  /// How much of each the next one covers.
  final double overlap;

  static const double _edgeWidth = 1.5;

  @override
  Widget build(BuildContext context) {
    final step = size.pixels - overlap;
    return SizedBox(
      width: personas.isEmpty ? 0 : size.pixels + step * (personas.length - 1),
      height: size.pixels,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (index, persona) in personas.indexed)
            Positioned(
              left: step * index,
              child: CustomPaint(
                painter: index == 0
                    ? null
                    : _OutlinePainter(
                        personaArtwork[persona]!,
                        edge,
                        _edgeWidth,
                      ),
                child: PersonaAvatar(persona, size: size),
              ),
            ),
        ],
      ),
    );
  }
}

class _CharacterPainter extends CustomPainter {
  _CharacterPainter(this.artwork, this.breath, this.blink)
    : super(repaint: Listenable.merge([breath, blink]));

  final PersonaArtwork artwork;
  final Animation<double> breath;
  final Animation<double> blink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / artworkSize);

    // The body swells and settles from its feet: 3 percent wider and 4 percent lower at most.
    final swell = (1 - math.cos(breath.value * 2 * math.pi)) / 2;
    canvas
      ..translate(24, 44)
      ..scale(1 + 0.03 * swell, 1 - 0.04 * swell)
      ..translate(-24, -44);

    for (final shape in artwork.shapes) {
      canvas.drawPath(shape.path, shape.paint);
    }
    // Open for most of the cycle, then a quick close and open.
    final closed = 1 - ((blink.value - 0.97).abs() / 0.03).clamp(0.0, 1.0);
    for (final eye in artwork.eyes) {
      canvas.drawOval(
        Rect.fromCenter(
          center: eye,
          width: artwork.eyeSize,
          height: artwork.eyeSize * (1 - 0.9 * closed),
        ),
        Paint()..color = faceColor,
      );
    }
  }

  @override
  bool shouldRepaint(_CharacterPainter old) => old.artwork != artwork;
}

class _OutlinePainter extends CustomPainter {
  const _OutlinePainter(this.artwork, this.color, this.width);

  final PersonaArtwork artwork;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / artworkSize;
    canvas.scale(scale);
    for (final shape in artwork.shapes) {
      canvas.drawPath(
        shape.path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = shape.paint.strokeWidth + 2 * width / scale,
      );
    }
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.artwork != artwork || old.color != color || old.width != width;
}
