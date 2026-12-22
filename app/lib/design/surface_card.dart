import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The rounded surface behind every card.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.children,
    this.edge,
    this.spacing = Space.s3,
    super.key,
  });

  final List<Widget> children;

  /// The colour of the edge, for a card about a persona's work.
  final Color? edge;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: edge ?? colors.line),
        borderRadius: Corners.card,
        boxShadow: Shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: children,
      ),
    );
  }
}
