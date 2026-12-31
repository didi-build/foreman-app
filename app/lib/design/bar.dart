import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/fold.dart';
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
    this.tag,
    this.inside,
  });

  final String label;

  /// What the amount is for, in a few words.
  final String? detail;

  /// A word that sets this one apart, such as "in use".
  final String? tag;
  final double value;

  /// The value as Didi reads it, such as "$1.52".
  final String text;
  final Persona? persona;

  /// Its colour in the chart above, if there is one.
  final Color? color;

  /// What opens under the amount, if there is more to show.
  final Widget? inside;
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
    // Amounts line up when only some of them open.
    final someOpen = bars.any((bar) => bar.inside != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s3,
      children: [
        for (final bar in bars)
          switch (bar.inside) {
            null => MergeSemantics(
              child: _BarLine(bar, largest: largest, leavesRoom: someOpen),
            ),
            final inside => _OpeningBar(
              bar,
              largest: largest,
              inside: inside,
              key: ValueKey(bar.label),
            ),
          },
      ],
    );
  }
}

/// An amount that opens in place.
class _OpeningBar extends StatefulWidget {
  const _OpeningBar(
    this.bar, {
    required this.largest,
    required this.inside,
    super.key,
  });

  final Bar bar;
  final double largest;
  final Widget inside;

  @override
  State<_OpeningBar> createState() => _OpeningBarState();
}

class _OpeningBarState extends State<_OpeningBar> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Tappable(
        onTap: () => setState(() => _open = !_open),
        expanded: _open,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: touchTarget),
          child: _BarLine(
            widget.bar,
            largest: widget.largest,
            leavesRoom: true,
            isOpen: _open,
          ),
        ),
      ),
      Fold(
        isOpen: _open,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.s4),
          child: widget.inside,
        ),
      ),
    ],
  );
}

class _BarLine extends StatelessWidget {
  const _BarLine(
    this.bar, {
    required this.largest,
    required this.leavesRoom,
    this.isOpen = false,
  });

  final Bar bar;
  final double largest;

  /// Whether the amount leaves room for an arrow after it.
  final bool leavesRoom;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final Bar(:label, :detail, :tag, :value, :text, :persona, :color) = bar;
    final muted = context.colors.textMuted;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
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
                  if (tag == null)
                    Text(label)
                  else
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: Space.s2,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        _Tag(tag),
                      ],
                    ),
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
                child: bar.inside == null
                    ? null
                    : LineIcon(
                        LineIcons.chevron,
                        flipped: isOpen,
                        color: muted,
                      ),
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

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Space.s2, vertical: 1),
    decoration: BoxDecoration(
      color: context.colors.action,
      borderRadius: Corners.pill,
    ),
    child: Text(
      text,
      style: context.text.labelSmall!.copyWith(
        color: context.colors.onAction,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
