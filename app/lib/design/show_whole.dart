import 'dart:math' as math;

import 'package:foreman_app/design/pills.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Brings what just opened into view, its top first, clear of the pills over the chat. It waits for
/// the frame to end, since an animation ends before its last size is laid out.
void showWhole(BuildContext context) =>
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) _show(context);
    });

void _show(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  final room = Scrollable.maybeOf(context)?.position.viewportDimension;
  if (room == null) return;
  const clear = FloatingPills.height;
  box.showOnScreen(
    rect: Rect.fromLTWH(
      0,
      -clear,
      box.size.width,
      math.min(box.size.height + 2 * clear, room),
    ),
    duration: Motion.quick,
    curve: Motion.ease,
  );
}
