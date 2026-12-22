import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// How many things wait for Didi. Nothing at all when none do.
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      padding: const EdgeInsets.symmetric(horizontal: Space.s1),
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
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
