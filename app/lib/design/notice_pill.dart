import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One short piece of news with one thing to do about it, and a cross to put it away.
class NoticePill extends StatelessWidget {
  const NoticePill({
    required this.text,
    required this.icon,
    this.onTap,
    this.onDismiss,
    this.progress,
    this.isProblem = false,
    super.key,
  });

  final String text;
  final LineIcons icon;

  /// Null while there is nothing to do but wait.
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  /// From 0 to 1: how much of the pill is filled.
  final double? progress;
  final bool isProblem;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final words = _words(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // A download would otherwise be read out at every percent.
      liveRegion: progress == null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.floating,
          borderRadius: Corners.pill,
          boxShadow: Shadows.floating,
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(color: colors.line),
            borderRadius: Corners.pill,
          ),
          child: ClipRRect(
            borderRadius: Corners.pill,
            child: Stack(
              children: [
                if (progress case final progress?)
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: progress.clamp(0, 1),
                      child: ColoredBox(color: colors.line),
                    ),
                  ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: switch (onTap) {
                        null => words,
                        final onTap => Tappable(
                          onTap: onTap,
                          corners: Corners.pill,
                          child: words,
                        ),
                      },
                    ),
                    if (onDismiss case final onDismiss?)
                      Tappable(
                        onTap: onDismiss,
                        label: 'Not now',
                        corners: Corners.pill,
                        child: SizedBox.square(
                          dimension: touchTarget,
                          child: Center(
                            child: LineIcon(
                              LineIcons.close,
                              size: 18,
                              color: colors.textMuted,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _words(BuildContext context) {
    final color = isProblem ? context.colors.problem : context.colors.text;
    return Container(
      constraints: const BoxConstraints(minHeight: touchTarget),
      padding: EdgeInsets.fromLTRB(
        14,
        Space.s2,
        onDismiss == null ? Space.s4 : Space.s1,
        Space.s2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.s2,
        children: [
          LineIcon(icon, size: 18, color: color),
          Flexible(
            child: Text(
              text,
              style: context.text.labelMedium!.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
