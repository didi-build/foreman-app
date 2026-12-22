import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// What a page says when it has nothing to show.
class EmptyCard extends StatelessWidget {
  const EmptyCard({required this.title, required this.text, super.key});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      spacing: Space.s1,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.text.titleMedium),
        ),
        Text(
          text,
          style: context.text.bodyLarge!.copyWith(
            color: context.colors.textMuted,
          ),
        ),
      ],
    );
  }
}
