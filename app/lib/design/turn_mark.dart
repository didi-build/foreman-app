import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

/// A dot when it waits for Didi, a ring while the team is on it, a barred circle when other work
/// comes first, and a pause when nobody is on it.
/// Decorative: the row says the same in words.
class TurnMark extends StatelessWidget {
  const TurnMark(this.turn, {required this.progress, super.key});

  final Turn turn;

  /// 0 to 1, or null when it is not being built.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return switch (turn) {
      Turn.didi => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: colors.action, shape: BoxShape.circle),
      ),
      Turn.team => SizedBox.square(
        dimension: 15,
        child: CircularProgressIndicator(
          value: progress ?? 0,
          strokeWidth: 2.5,
          color: colors.textMuted,
          backgroundColor: colors.line,
        ),
      ),
      Turn.otherWork => LineIcon(
        LineIcons.blocked,
        size: 17,
        color: colors.textMuted,
      ),
      Turn.nobody => LineIcon(
        LineIcons.pause,
        size: 16,
        color: colors.textMuted,
      ),
    };
  }
}
