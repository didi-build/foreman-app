import 'dart:async';

import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The room to leave under a page's last row, so that it can move clear of the pill.
const undoPillRoom = 96.0;

/// Says for a few seconds, over the end of the page, what a tap just did, with a way to take it
/// back. It outlives the page, so the page may close with the tap.
void showUndoPill(
  BuildContext context,
  String text, {
  required Future<void> Function() undo,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final colors = context.colors;
  final words = context.text.bodyLarge;
  // With a screen reader there is no hurry: it stays until Didi puts it away.
  final stays = MediaQuery.accessibleNavigationOf(context);

  void show(String text, {VoidCallback? onUndo}) => messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(text, style: words),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: colors.floating,
        shape: RoundedRectangleBorder(
          borderRadius: Corners.pill,
          side: BorderSide(color: colors.control),
        ),
        margin: const EdgeInsets.all(Space.s4),
        duration: const Duration(seconds: 6),
        persist: stays,
        showCloseIcon: stays,
        closeIconColor: colors.textMuted,
        action: onUndo == null
            ? null
            : SnackBarAction(
                label: 'Undo',
                textColor: colors.text,
                onPressed: onUndo,
              ),
      ),
    );

  Future<void> takeBack() async {
    try {
      await undo();
    } on Exception catch (error) {
      debugPrint('Undo failed: $error');
      show('That did not go through. Try again.', onUndo: takeBack);
    }
  }

  show(text, onUndo: takeBack);
}
