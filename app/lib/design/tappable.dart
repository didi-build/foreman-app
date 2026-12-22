import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A surface Didi can tap, with the app's focus ring. For everything that is not a plain button.
class Tappable extends StatefulWidget {
  const Tappable({
    required this.onTap,
    required this.child,
    this.label,
    this.hint,
    this.expanded,
    this.selected,
    this.color,
    this.border = BorderSide.none,
    this.corners = Corners.small,
    this.shadows = const [],
    super.key,
  });

  final VoidCallback onTap;
  final Widget child;

  /// What a screen reader says instead of the text inside.
  final String? label;
  final String? hint;

  /// For something that opens in place: whether it is open.
  final bool? expanded;

  /// For one of several: whether it is the one shown now.
  final bool? selected;
  final Color? color;
  final BorderSide border;
  final BorderRadius corners;
  final List<BoxShadow> shadows;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final Tappable(:label, :child, :corners, :color) = widget;
    final ringed =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return MergeSemantics(
      child: Semantics(
        button: true,
        label: label,
        hint: widget.hint,
        expanded: widget.expanded,
        selected: widget.selected,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: corners,
            boxShadow: widget.shadows,
          ),
          child: Material(
            type: color == null
                ? MaterialType.transparency
                : MaterialType.canvas,
            color: color,
            shape: RoundedRectangleBorder(
              borderRadius: corners,
              side: ringed
                  ? const BorderSide(color: ForemanColors.focus, width: 3)
                  : widget.border,
            ),
            child: InkWell(
              borderRadius: corners,
              onTap: widget.onTap,
              onFocusChange: (focused) => setState(() => _focused = focused),
              child: label == null ? child : ExcludeSemantics(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
