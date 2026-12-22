import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Answers to tap under a question. Didi can always write one instead.
class ChoiceList extends StatelessWidget {
  const ChoiceList(
    this.options, {
    required this.onChoose,
    this.recommended,
    super.key,
  });

  final List<String> options;
  final ValueChanged<String> onChoose;

  /// The index of the option the persona would pick.
  final int? recommended;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final (index, option) in options.indexed)
          Tappable(
            onTap: () => onChoose(option),
            hint: index == recommended ? 'Recommended' : null,
            corners: Corners.pill,
            color: index == recommended ? colors.action : colors.page,
            border: BorderSide(
              color: index == recommended ? colors.action : colors.control,
              width: 1.5,
            ),
            child: Container(
              constraints: const BoxConstraints(minHeight: touchTarget),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
              child: Text(
                option,
                style: index == recommended
                    ? context.text.labelLarge!.copyWith(color: colors.onAction)
                    : context.text.bodyLarge,
              ),
            ),
          ),
      ],
    );
  }
}

/// Layouts to choose from, each with a small sketch. The sketches are only placeholders.
class DesignOptions extends StatelessWidget {
  const DesignOptions(this.options, {required this.onPick, super.key});

  final List<String> options;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s2,
        children: [
          for (final (index, option) in options.indexed)
            Expanded(
              child: Tappable(
                onTap: () => onPick(option),
                border: BorderSide(color: context.colors.control, width: 1.5),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Space.s2,
                    children: [
                      _Sketch(heights: index.isEven ? [1, 1, 1, 1] : [1, 2, 1]),
                      Text(
                        option,
                        style: context.text.labelLarge!.copyWith(height: 1.2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Sketch extends StatelessWidget {
  const _Sketch({required this.heights});

  /// How tall each block is, next to the others.
  final List<int> heights;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 84,
      padding: const EdgeInsets.all(Space.s2),
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          for (final (index, height) in heights.indexed)
            Expanded(
              flex: height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: index == 1 ? colors.action : colors.line,
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
