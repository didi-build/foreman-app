import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A summary that opens in place.
class ExpandCard extends StatefulWidget {
  const ExpandCard({
    required this.title,
    required this.headline,
    required this.detail,
    required this.children,
    super.key,
  });

  final String title;

  /// The one thing to know without opening it.
  final String headline;
  final String detail;
  final List<Widget> children;

  @override
  State<ExpandCard> createState() => _ExpandCardState();
}

class _ExpandCardState extends State<ExpandCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final ExpandCard(:title, :headline, :detail, :children) = widget;
    final muted = context.colors.textMuted;
    return SurfaceCard(
      spacing: 0,
      children: [
        Tappable(
          onTap: () => setState(() => _open = !_open),
          expanded: _open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.s1,
            children: [
              Row(
                children: [
                  Expanded(child: Text(title, style: context.text.titleMedium)),
                  LineIcon(LineIcons.chevron, flipped: _open, color: muted),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                children: [
                  Text(headline, style: context.text.headlineSmall),
                  Text(
                    detail,
                    style: context.text.bodySmall!.copyWith(color: muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: Motion.quick,
          curve: Motion.ease,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.only(top: Space.s3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: children,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
