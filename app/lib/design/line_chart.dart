import 'dart:math' as math;

import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One line of a [LineChart]: a value for each day, or null where there is none.
class ChartLine {
  const ChartLine({required this.values, required this.color});

  final List<double?> values;
  final Color color;

  double get highest => values.nonNulls.fold(0, math.max);
}

/// Several measures over the same days, one day chosen. Each line has its own scale, up to its
/// highest day, because the measures have different units. So it has no amounts beside it: what
/// is under the chart gives the chosen day's.
class LineChart extends StatelessWidget {
  const LineChart({
    required this.name,
    required this.days,
    required this.lines,
    required this.chosen,
    required this.onChoose,
    super.key,
  });

  static const _plotHeight = 130.0;

  /// What the chart shows, for a screen reader.
  final String name;

  /// The label of each day, oldest first.
  final List<String> days;
  final List<ChartLine> lines;
  final int chosen;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    TextPainter label(String text, {required bool isChosen}) => TextPainter(
      text: TextSpan(
        text: text,
        style: context.text.labelSmall!.copyWith(
          color: isChosen ? colors.text : colors.textMuted,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final dates = [
      for (final (index, day) in days.indexed)
        label(day, isChosen: index == chosen),
    ];
    final last = days.length - 1;
    return Semantics(
      container: true,
      slider: true,
      label: name,
      value: days[chosen],
      increasedValue: days[math.min(chosen + 1, last)],
      decreasedValue: days[math.max(chosen - 1, 0)],
      onIncrease: chosen < last ? () => onChoose(chosen + 1) : null,
      onDecrease: chosen > 0 ? () => onChoose(chosen - 1) : null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slot = constraints.maxWidth / days.length;
          return GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => onChoose(
              (details.localPosition.dx / slot).floor().clamp(0, last),
            ),
            child: CustomPaint(
              size: Size(
                constraints.maxWidth,
                _plotHeight + dates.first.height + Space.s2,
              ),
              painter: _LinesPainter(
                lines: lines,
                dates: dates,
                chosen: chosen,
                plotHeight: _plotHeight,
                bandColor: colors.soft,
                gridColor: colors.line,
                surface: colors.card,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LinesPainter extends CustomPainter {
  _LinesPainter({
    required this.lines,
    required this.dates,
    required this.chosen,
    required this.plotHeight,
    required this.bandColor,
    required this.gridColor,
    required this.surface,
  });

  /// The room above the highest point and under the lowest, for a dot.
  static const _margin = 8.0;

  final List<ChartLine> lines;
  final List<TextPainter> dates;
  final int chosen;
  final double plotHeight;
  final Color bandColor;
  final Color gridColor;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / dates.length;
    double middleOf(int index) => slot * (index + 0.5);
    final band = math.min(slot, 44.0);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(middleOf(chosen) - band / 2, 0, band, plotHeight),
          const Radius.circular(8),
        ),
        Paint()..color = bandColor,
      )
      ..drawLine(
        Offset(0, plotHeight),
        Offset(size.width, plotHeight),
        Paint()..color = gridColor,
      );
    for (final line in lines) {
      _paintLine(canvas, line, middleOf);
    }
    _paintDates(canvas, size.width, middleOf);
  }

  void _paintLine(
    Canvas canvas,
    ChartLine line,
    double Function(int index) middleOf,
  ) {
    final highest = line.highest;
    Offset? pointAt(int index) => switch (line.values[index]) {
      null => null,
      final value => Offset(
        middleOf(index),
        plotHeight -
            _margin -
            (highest == 0 ? 0 : value / highest) * (plotHeight - 2 * _margin),
      ),
    };
    final path = Path();
    final count = line.values.length;
    for (var index = 0; index < count; index++) {
      final point = pointAt(index);
      if (point == null) continue;
      final before = index == 0 ? null : pointAt(index - 1);
      if (before == null) {
        path.moveTo(point.dx, point.dy);
        // A day with nothing on either side has no line, so it shows as a dot.
        if (index + 1 == count || pointAt(index + 1) == null) {
          canvas.drawCircle(point, 2.5, Paint()..color = line.color);
        }
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    if (pointAt(chosen) case final point?) {
      canvas
        ..drawCircle(point, 6, Paint()..color = surface)
        ..drawCircle(point, 4.5, Paint()..color = line.color);
    }
  }

  /// The chosen date, and the first and the last where they have room beside it.
  void _paintDates(
    Canvas canvas,
    double width,
    double Function(int index) middleOf,
  ) {
    double leftOf(int index) {
      final date = dates[index];
      return (middleOf(index) - date.width / 2).clamp(0, width - date.width);
    }

    final left = leftOf(chosen);
    final right = left + dates[chosen].width;
    for (final index in {0, dates.length - 1, chosen}) {
      final start = leftOf(index);
      final overlaps =
          start < right + Space.s3 &&
          start + dates[index].width + Space.s3 > left;
      if (index != chosen && overlaps) continue;
      dates[index].paint(canvas, Offset(start, plotHeight + Space.s2));
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) => true;
}
