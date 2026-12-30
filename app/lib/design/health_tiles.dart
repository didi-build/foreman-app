import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The one large tile, for what is broken. A tap anywhere on it does [action].
class AlarmTile extends StatelessWidget {
  const AlarmTile({
    required this.eyebrow,
    required this.title,
    required this.action,
    required this.onTap,
    this.more,
    super.key,
  });

  final String eyebrow;
  final String title;

  /// What else is broken, in small.
  final String? more;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const color = ForemanColors.onAlarm;
    final small = context.text.labelMedium!.copyWith(
      color: color,
      fontWeight: FontWeight.w700,
    );
    return Tappable(
      onTap: onTap,
      color: ForemanColors.alarm,
      corners: Corners.large,
      child: Padding(
        padding: const EdgeInsets.all(Space.s5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(eyebrow, style: small),
            const SizedBox(height: Space.s1),
            Text(
              title,
              style: context.text.headlineSmall!.copyWith(
                color: color,
                fontSize: FontSizes.alarm,
                height: 1.2,
              ),
            ),
            if (more case final more?) ...[
              const SizedBox(height: Space.s2),
              Text(more, style: context.text.bodySmall!.copyWith(color: color)),
            ],
            const SizedBox(height: Space.s5),
            Row(
              spacing: Space.s1,
              children: [
                Flexible(
                  child: Text(
                    action,
                    style: context.text.labelLarge!.copyWith(color: color),
                  ),
                ),
                const LineIcon(LineIcons.forward, color: color, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum TileWeight { quiet, needsLook, broken }

/// A small tile for everything that is not broken, or not the worst.
class QuietTile extends StatelessWidget {
  const QuietTile({
    required this.name,
    required this.status,
    required this.weight,
    required this.onTap,
    this.expanded,
    super.key,
  });

  final String name;
  final String status;
  final TileWeight weight;
  final VoidCallback onTap;

  /// For a tile that opens in place: whether it is open.
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tappable(
      onTap: onTap,
      expanded: expanded,
      color: colors.soft,
      corners: Corners.card,
      border: expanded ?? false
          ? BorderSide(color: colors.control, width: 1.5)
          : BorderSide.none,
      child: Padding(
        padding: const EdgeInsets.all(Space.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: Space.s3,
          children: [
            Text(name, style: context.text.labelMedium),
            Text(
              status,
              style: context.text.bodySmall!.copyWith(
                color: switch (weight) {
                  TileWeight.quiet => colors.textMuted,
                  TileWeight.needsLook => colors.text,
                  TileWeight.broken => colors.problem,
                },
                fontWeight: weight == TileWeight.quiet ? null : FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiles of one size, three in a row, or fewer when Didi reads with large text.
class TileRows extends StatelessWidget {
  const TileRows(this.tiles, {super.key});

  final List<Widget> tiles;

  static const double _height = 88;
  static const double _gap = Space.s2;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final columns = scale > 1.6 ? 1 : (scale > 1.2 ? 2 : 3);
    return Column(
      spacing: _gap,
      children: [
        for (var start = 0; start < tiles.length; start += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                for (var place = start; place < start + columns; place++)
                  Expanded(
                    child: place < tiles.length
                        ? ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: columns == 1 ? touchTarget : _height,
                            ),
                            child: tiles[place],
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
