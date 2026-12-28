import 'package:foreman_app/design/svg_path.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

enum LineIcons {
  back('M15 5l-7 7 7 7'),
  check('M5 12.5l4.5 4.5L19 7.5'),
  chevron('M6 9l6 6 6-6'),
  close('M7 7l10 10M17 7L7 17'),
  download('M12 4v11M7 10.5l5 5 5-5M5 20h14'),
  needsMe(
    'M4 6l1.5 1.5L8 5M4 12.5l1.5 1.5L8 11.5M4 19l1.5 1.5L8 18M12 6.5h8M12 13h8M12 19.5h8',
  ),
  forward('M9 6l6 6-6 6'),
  insights('M4 20h16M7 16v-4M12 16V5M17 16V9'),
  blocked('M12 3.5a8.5 8.5 0 1 0 0 17a8.5 8.5 0 1 0 0-17M6 6l12 12'),
  menu('M4 7h16M4 12h16M4 17h10'),
  pause('M8 5v14M16 5v14'),
  plans('M5 4h14v16H5zM9 9h6M9 13h6M9 17h3'),
  send('M12 19V5M5 12l7-7 7 7'),
  settings(
    'M4 7h9M19 7h1M4 17h1M11 17h9M13.4 7a2.6 2.6 0 1 0 5.2 0a2.6 2.6 0 1 0-5.2 0'
    'M5.4 17a2.6 2.6 0 1 0 5.2 0a2.6 2.6 0 1 0-5.2 0',
  );

  const LineIcons(this.data);

  /// An SVG path on a grid of 24.
  final String data;
}

/// A line icon in the text's colour. Decorative: the control around it carries the label.
class LineIcon extends StatelessWidget {
  const LineIcon(
    this.icon, {
    this.flipped = false,
    this.color,
    this.size = 22,
    super.key,
  });

  final LineIcons icon;

  /// Turns a chevron over, for something that is open.
  final bool flipped;
  final Color? color;

  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedRotation(
      turns: flipped ? 0.5 : 0,
      duration: Motion.quick,
      child: CustomPaint(
        size: Size.square(size),
        painter: _LinePainter(icon, color ?? context.colors.text),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter(this.icon, this.color);

  static final _paths = {
    for (final icon in LineIcons.values) icon: svgPath(icon.data),
  };

  final LineIcons icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        _paths[icon]!,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.icon != icon || old.color != color;
}
