import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The parts of a small graph on one line, each with its amount.
class ChartLegend extends StatelessWidget {
  const ChartLegend(this.parts, {super.key});

  final List<({String label, Color color})> parts;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: Space.s3,
    runSpacing: Space.s1,
    children: [
      for (final (:label, :color) in parts)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            ColourMark(color),
            Flexible(
              child: Text(
                label,
                style: context.text.bodySmall!.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ),
          ],
        ),
    ],
  );
}
