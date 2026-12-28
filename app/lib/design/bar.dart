import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// A thin bar, filled to [share] of its width. Decorative: the number is in the text beside it.
class ShareBar extends StatelessWidget {
  const ShareBar(this.share, {required this.color, super.key});

  /// 0 to 1.
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      child: ColoredBox(
        color: context.colors.line,
        child: AnimatedFractionallySizedBox(
          widthFactor: share,
          alignment: Alignment.centerLeft,
          duration: Motion.slow,
          curve: Motion.ease,
          child: Container(
            height: 7,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
            ),
          ),
        ),
      ),
    );
  }
}

class Bar {
  const Bar({
    required this.label,
    required this.value,
    required this.text,
    this.persona,
    this.color,
  });

  final String label;
  final double value;

  /// The value as Didi reads it, such as "$1.52".
  final String text;
  final Persona? persona;

  /// Its colour in the chart above, if there is one.
  final Color? color;
}

/// Amounts side by side, each bar measured against the largest.
class BarList extends StatelessWidget {
  const BarList(this.bars, {super.key});

  final List<Bar> bars;

  @override
  Widget build(BuildContext context) {
    final largest = bars.fold<double>(
      0,
      (most, bar) => bar.value > most ? bar.value : most,
    );
    return Column(
      spacing: Space.s3,
      children: [
        for (final Bar(:label, :value, :text, :persona, :color) in bars)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 5,
            children: [
              MergeSemantics(
                child: Row(
                  spacing: Space.s2,
                  children: [
                    if (persona != null)
                      PersonaAvatar(persona, size: PersonaAvatarSize.small),
                    if (color != null) ColourMark(color),
                    Expanded(child: Text(label)),
                    Text(text, style: context.text.labelLarge),
                  ],
                ),
              ),
              ShareBar(
                largest == 0 ? 0 : value / largest,
                color: color ?? context.colors.action,
              ),
            ],
          ),
      ],
    );
  }
}
