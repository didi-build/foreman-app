import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A card that leads with one amount, with its graph or details below.
class AmountCard extends StatelessWidget {
  const AmountCard({
    required this.title,
    required this.headline,
    required this.detail,
    required this.children,
    super.key,
  });

  final String title;
  final String headline;
  final String detail;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    children: [
      MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.s1,
          children: [
            Text(title, style: context.text.titleMedium),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              children: [
                Text(headline, style: context.text.headlineSmall),
                Text(
                  detail,
                  style: context.text.bodySmall!.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ...children,
    ],
  );
}
