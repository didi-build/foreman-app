import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tappable.dart';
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
    this.detail,
    this.onOpen,
  });

  final String label;

  /// What the amount is for, in a few words.
  final String? detail;
  final double value;

  /// The value as Didi reads it, such as "$1.52".
  final String text;
  final Persona? persona;

  /// Its colour in the chart above, if there is one.
  final Color? color;

  /// Opens the page behind the amount, if there is one.
  final VoidCallback? onOpen;
}

/// Amounts side by side, each bar measured against the largest, or against [full].
class BarList extends StatelessWidget {
  const BarList(this.bars, {this.full, super.key});

  final List<Bar> bars;

  /// The value that fills a bar, for shares of a whole.
  final double? full;

  @override
  Widget build(BuildContext context) {
    final largest =
        full ??
        bars.fold<double>(
          0,
          (most, bar) => bar.value > most ? bar.value : most,
        );
    // Amounts line up when only some of them open a page.
    final someOpen = bars.any((bar) => bar.onOpen != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s3,
      children: [
        for (final bar in bars)
          switch (bar.onOpen) {
            null => MergeSemantics(
              child: _BarLine(bar, largest: largest, leavesRoom: someOpen),
            ),
            final onOpen => Tappable(
              onTap: onOpen,
              child: _BarLine(bar, largest: largest, leavesRoom: true),
            ),
          },
      ],
    );
  }
}

class _BarLine extends StatelessWidget {
  const _BarLine(this.bar, {required this.largest, required this.leavesRoom});

  final Bar bar;
  final double largest;

  /// Whether the amount leaves room for an arrow after it.
  final bool leavesRoom;

  @override
  Widget build(BuildContext context) {
    final Bar(:label, :detail, :value, :text, :persona, :color) = bar;
    final muted = context.colors.textMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 5,
      children: [
        Row(
          spacing: Space.s2,
          children: [
            if (persona != null)
              PersonaAvatar(persona, size: PersonaAvatarSize.small),
            if (color != null) ColourMark(color),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label),
                  if (detail != null)
                    Text(
                      detail,
                      style: context.text.bodySmall!.copyWith(color: muted),
                    ),
                ],
              ),
            ),
            Text(text, style: context.text.labelLarge),
            if (leavesRoom)
              SizedBox(
                width: 22,
                child: bar.onOpen == null
                    ? null
                    : LineIcon(LineIcons.forward, color: muted),
              ),
          ],
        ),
        ShareBar(
          largest == 0 ? 0 : value / largest,
          color: color ?? context.colors.action,
        ),
      ],
    );
  }
}
