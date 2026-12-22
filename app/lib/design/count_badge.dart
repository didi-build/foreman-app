import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// How many things wait for Didi. Nothing at all when none do.
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {this.isLarge = false, super.key});

  final int count;

  /// For a row or a tab. The small one sits on a button's corner.
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    return Container(
      constraints: BoxConstraints(minWidth: isLarge ? 22 : 18),
      padding: EdgeInsets.symmetric(horizontal: isLarge ? 6 : Space.s1),
      decoration: BoxDecoration(
        color: context.colors.action,
        borderRadius: Corners.pill,
      ),
      child: Text(
        '$count',
        semanticsLabel: '$count waiting for you',
        textAlign: TextAlign.center,
        style: context.text.labelSmall!.copyWith(
          color: context.colors.onAction,
          fontSize: isLarge ? 13 : null,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
