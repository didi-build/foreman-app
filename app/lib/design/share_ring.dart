import 'dart:math' as math;

import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A share of a whole as a ring, with the percentage inside.
class ShareRing extends StatelessWidget {
  const ShareRing(this.share, {required this.color, super.key});

  /// 0 to 1.
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RingPainter(share, color: color, track: context.colors.line),
    child: SizedBox.square(
      dimension: 60,
      child: Center(
        child: Text(
          '${(100 * share).round()}%',
          style: context.text.bodySmall!.copyWith(fontWeight: FontWeight.w800),
          // More does not fit in the ring.
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: 1.2),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.share, {required this.color, required this.track});

  static const _width = 6.0;

  final double share;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(_width / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(ring, line..color = track);
    if (share > 0) {
      canvas.drawArc(
        ring,
        -math.pi / 2,
        2 * math.pi * share,
        false,
        line..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.share != share || old.color != color || old.track != track;
}
