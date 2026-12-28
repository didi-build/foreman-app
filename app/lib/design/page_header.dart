import 'package:foreman_app/design/count_badge.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

class HeaderAction {
  const HeaderAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count = 0,
  });

  final LineIcons icon;
  final String label;
  final VoidCallback onTap;

  /// How many things wait behind it.
  final int count;
}

/// The top of every page: a way to the menu or back, and what the page is.
class PageHeader extends StatelessWidget {
  const PageHeader({
    required this.title,
    this.subtitle,
    this.start,
    this.face,
    this.aside,
    super.key,
  });

  static const double _side = 10;

  /// How far the button at the start reaches, for what floats over the header to keep clear.
  static const double startWidth = _side + touchTarget;

  final String title;
  final String? subtitle;
  final HeaderAction? start;

  /// A character beside the title.
  final Widget? face;

  /// Something that only shows at the end, such as the characters in a thread.
  final Widget? aside;

  @override
  Widget build(BuildContext context) {
    final PageHeader(:start, :subtitle) = this;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _side, vertical: 6),
      child: Row(
        spacing: Space.s2,
        children: [
          if (start != null)
            _HeaderButton(start)
          else
            const SizedBox(height: touchTarget),
          ?face,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium!.copyWith(
                      fontSize: 17,
                      height: 1.2,
                    ),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall!.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          ?aside,
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton(this.action);

  final HeaderAction action;

  @override
  Widget build(BuildContext context) {
    final HeaderAction(:icon, :label, :count, :onTap) = action;
    return Tappable(
      onTap: onTap,
      label: count == 0 ? label : '$label, $count waiting for you',
      corners: Corners.pill,
      child: SizedBox.square(
        dimension: touchTarget,
        child: Stack(
          alignment: Alignment.center,
          children: [
            LineIcon(icon),
            Positioned(top: 2, right: 0, child: CountBadge(count)),
          ],
        ),
      ),
    );
  }
}
