import 'package:foreman_app/design/count_badge.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One of several things to show.
class ViewOption<T> {
  const ViewOption(this.value, this.label, {this.count = 0});

  final T value;
  final String label;

  /// How many things there wait for Didi.
  final int count;
}

/// A few views of the same thing, one shown at a time.
class TabSwitch<T> extends StatelessWidget {
  const TabSwitch({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final List<ViewOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: colors.soft,
          borderRadius: Corners.small,
        ),
        child: Row(
          children: [
            for (final option in options)
              Expanded(
                // Longer names get more of the width.
                flex: 4 + option.label.length + (option.count == 0 ? 0 : 4),
                child: _Option(
                  option,
                  isChosen: option.value == value,
                  onChanged: onChanged,
                  chosenColor: colors.card,
                  corners: const BorderRadius.all(Radius.circular(11)),
                  padding: 6,
                  style: context.text.labelMedium!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One filter in a row that scrolls sideways when it is long.
class FilterRow<T> extends StatelessWidget {
  const FilterRow({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final List<ViewOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.s4),
        child: Row(
          spacing: 6,
          children: [
            for (final option in options)
              _Option(
                option,
                isChosen: option.value == value,
                onChanged: onChanged,
                chosenColor: colors.soft,
                corners: Corners.pill,
                padding: 14,
                style: context.text.bodyLarge!.copyWith(
                  color: option.value == value ? null : colors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Filters of which any number can be on, on as many lines as they need.
class FilterToggles<T> extends StatelessWidget {
  const FilterToggles({
    required this.label,
    required this.options,
    required this.on,
    required this.onToggle,
    super.key,
  });

  final String label;
  final List<ViewOption<T>> options;
  final Set<T> on;
  final ValueChanged<T> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final option in options)
            _Option(
              option,
              isChosen: on.contains(option.value),
              onChanged: onToggle,
              chosenColor: colors.soft,
              border: BorderSide(
                color: on.contains(option.value) ? colors.text : colors.line,
              ),
              corners: Corners.pill,
              padding: 14,
              style: context.text.labelMedium!,
            ),
        ],
      ),
    );
  }
}

class _Option<T> extends StatelessWidget {
  const _Option(
    this.option, {
    required this.isChosen,
    required this.onChanged,
    required this.chosenColor,
    required this.corners,
    required this.padding,
    required this.style,
    this.border = BorderSide.none,
  });

  final ViewOption<T> option;
  final bool isChosen;
  final ValueChanged<T> onChanged;
  final Color chosenColor;
  final BorderRadius corners;
  final double padding;
  final TextStyle style;
  final BorderSide border;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: () => onChanged(option.value),
      selected: isChosen,
      color: isChosen ? chosenColor : null,
      corners: corners,
      border: border,
      child: Container(
        constraints: const BoxConstraints(minHeight: touchTarget),
        padding: EdgeInsets.symmetric(horizontal: padding),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          spacing: option.count == 0 ? 0 : 6,
          children: [
            Flexible(
              child: Text(
                option.label,
                textAlign: TextAlign.center,
                style: style.copyWith(
                  fontWeight: isChosen ? FontWeight.w700 : null,
                ),
              ),
            ),
            CountBadge(option.count, isLarge: true),
          ],
        ),
      ),
    );
  }
}
