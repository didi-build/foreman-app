import 'dart:math' as math;

import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One column: its parts from the bottom up, each with its colour.
class ChartColumn {
  const ChartColumn({required this.label, required this.parts});

  /// What the column stands for, such as "Dec 5".
  final String label;
  final List<({double value, Color color})> parts;

  double get total => parts.fold(0, (sum, part) => sum + part.value);
}

/// Amounts over time, one column for each day. A touch on a column shows its amount.
class ColumnChart extends StatefulWidget {
  const ColumnChart({
    required this.name,
    required this.columns,
    required this.format,
    required this.formatAxis,
    this.most = 'Most on',
    super.key,
  });

  /// What the chart shows, for a screen reader.
  final String name;
  final List<ChartColumn> columns;

  /// An amount in words, such as "$9.38".
  final String Function(double value) format;

  /// A round amount beside a grid line, such as "$5".
  final String Function(double value) formatAxis;

  /// The words before the highest column's label.
  final String most;

  @override
  State<ColumnChart> createState() => _ColumnChartState();
}

class _ColumnChartState extends State<ColumnChart> {
  static const _plotHeight = 110.0;

  /// The column Didi touched last.
  int? _touched;

  int? get _highest {
    int? highest;
    for (final (index, column) in widget.columns.indexed) {
      if (column.total > 0 &&
          (highest == null || column.total > widget.columns[highest].total)) {
        highest = index;
      }
    }
    return highest;
  }

  @override
  Widget build(BuildContext context) {
    final ColumnChart(:name, :columns, :format, :formatAxis) = widget;
    final colors = context.colors;
    final style = context.text.labelSmall!.copyWith(color: colors.textMuted);
    final highest = _highest;
    final touched = _touched;
    final shown = touched != null && touched < columns.length
        ? touched
        : highest;
    String amount(int index) =>
        '${columns[index].label}: ${format(columns[index].total)}';
    final caption = shown == null
        ? 'Nothing yet'
        : shown == highest
        ? '${widget.most} ${amount(shown)}'
        : amount(shown);

    // Large text keeps the chart readable by growing its labels only a little.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    TextPainter label(String text) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();

    final step = _stepFor(highest == null ? 0 : columns[highest].total);
    final top = math.max(
      highest == null ? 0.0 : columns[highest].total,
      step * 2,
    );
    final lines = [
      for (var line = 0; line * step <= top * 1.0001; line++)
        (value: line * step, label: label(formatAxis(line * step))),
    ];
    final gutter =
        lines.fold<double>(
          0,
          (most, line) => math.max(most, line.label.width),
        ) +
        Space.s2;
    final lineHeight = lines.first.label.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s2,
      children: [
        Text(
          caption,
          style: context.text.bodySmall!.copyWith(color: colors.textMuted),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final slot = (constraints.maxWidth - gutter) / columns.length;
            void touch(Offset at) => setState(
              () => _touched = ((at.dx - gutter) / slot).floor().clamp(
                0,
                columns.length - 1,
              ),
            );
            return Semantics(
              label: name,
              child: GestureDetector(
                excludeFromSemantics: true,
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) => touch(details.localPosition),
                child: CustomPaint(
                  size: Size(
                    constraints.maxWidth,
                    _plotHeight + lineHeight * 1.5 + Space.s2,
                  ),
                  painter: _ChartPainter(
                    columns: columns,
                    lines: lines,
                    dates: [for (final column in columns) label(column.label)],
                    top: top,
                    gutter: gutter,
                    plot: Rect.fromLTRB(
                      gutter,
                      lineHeight / 2,
                      constraints.maxWidth,
                      lineHeight / 2 + _plotHeight,
                    ),
                    touched: touched,
                    gridColor: colors.line,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// The shape of a [ColumnChart] in little room: no amounts, no dates and nothing to touch.
class MiniColumnChart extends StatelessWidget {
  const MiniColumnChart({required this.name, required this.columns, super.key});

  /// What the chart shows, for a screen reader.
  final String name;
  final List<ChartColumn> columns;

  @override
  Widget build(BuildContext context) => Semantics(
    label: name,
    child: SizedBox(
      height: 72,
      child: LayoutBuilder(
        builder: (context, constraints) => CustomPaint(
          size: constraints.biggest,
          painter: _ChartPainter(
            columns: columns,
            top: columns.fold(
              0,
              (most, column) => math.max(most, column.total),
            ),
            plot: Offset.zero & constraints.biggest,
            gridColor: context.colors.line,
          ),
        ),
      ),
    ),
  );
}

/// The distance between two grid lines: 1, 2 or 5 of a power of ten, for two or three lines.
double _stepFor(double largest) {
  if (largest <= 0) return 1;
  final power = math
      .pow(10, (math.log(largest / 2) / math.ln10).floor())
      .toDouble();
  final wanted = largest / 2 / power;
  return power *
      (wanted >= 5
          ? 5
          : wanted >= 2
          ? 2
          : 1);
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.columns,
    required this.top,
    required this.plot,
    required this.gridColor,
    this.lines = const [],
    this.dates = const [],
    this.gutter = 0,
    this.touched,
  });

  final List<ChartColumn> columns;
  final List<({double value, TextPainter label})> lines;
  final List<TextPainter> dates;
  final double top;
  final double gutter;
  final Rect plot;
  final int? touched;
  final Color gridColor;

  double _heightOf(double value) => plot.height * value / top;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = gridColor;
    for (final (:value, :label) in lines) {
      final y = plot.bottom - _heightOf(value);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      label.paint(
        canvas,
        Offset(gutter - Space.s2 - label.width, y - label.height / 2),
      );
    }
    final slot = plot.width / columns.length;
    for (final (index, column) in columns.indexed) {
      _paintColumn(canvas, column, plot.left + slot * index, slot, index);
    }
    if (dates.isNotEmpty) _paintDates(canvas, slot);
  }

  void _paintColumn(
    Canvas canvas,
    ChartColumn column,
    double left,
    double slot,
    int index,
  ) {
    if (column.total <= 0) return;
    // A small amount still shows as a thin line.
    final height = math.max(_heightOf(column.total), 1.5);
    final width = math.min(slot - 2, 24.0);
    final shape = RRect.fromRectAndCorners(
      Rect.fromLTWH(
        left + (slot - width) / 2,
        plot.bottom - height,
        width,
        height,
      ),
      topLeft: Radius.circular(math.min(3, height)),
      topRight: Radius.circular(math.min(3, height)),
    );
    canvas
      ..save()
      ..clipRRect(shape);
    var bottom = plot.bottom;
    for (final (:value, :color) in column.parts) {
      if (value <= 0) continue;
      final part = height * value / column.total;
      // The card shows through between two parts.
      final gap = bottom < plot.bottom && part > 3 ? 1.5 : 0.0;
      canvas.drawRect(
        Rect.fromLTRB(shape.left, bottom - part, shape.right, bottom - gap),
        Paint()
          ..color = touched == null || touched == index
              ? color
              : color.withValues(alpha: 0.45),
      );
      bottom -= part;
    }
    canvas.restore();
  }

  /// The first and the last date, and those between them that have room.
  void _paintDates(Canvas canvas, double slot) {
    final y = plot.bottom + Space.s2;
    final last = dates.last;
    final lastLeft = plot.right - last.width;
    last.paint(canvas, Offset(lastLeft, y));
    final widest = dates.fold<double>(
      0,
      (most, date) => math.max(most, date.width),
    );
    final every = math.max(1, ((widest + Space.s6) / slot).ceil());
    for (var index = 0; index < dates.length - 1; index += every) {
      final left = plot.left + slot * index;
      if (left + dates[index].width + Space.s3 > lastLeft) break;
      dates[index].paint(canvas, Offset(left, y));
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}

/// The small square that ties a name to its colour in a chart.
class ColourMark extends StatelessWidget {
  const ColourMark(this.color, {super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 9,
    height: 9,
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.all(Radius.circular(3)),
    ),
  );
}
