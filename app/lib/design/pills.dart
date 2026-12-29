import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A row of pills that floats over the chat and scrolls sideways. Only the pills take taps and
/// drags: what shows between them stays part of the chat.
class FloatingPills extends StatelessWidget {
  const FloatingPills({required this.label, required this.pills, super.key});

  /// The room a row takes, for the chat behind it to keep clear.
  static const double height = 62;

  final String label;
  final List<Widget> pills;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        hitTestBehavior: HitTestBehavior.deferToChild,
        padding: const EdgeInsets.fromLTRB(Space.s3, Space.s1, Space.s3, 14),
        clipBehavior: Clip.none,
        child: Row(spacing: 7, children: pills),
      ),
    );
  }
}

/// Something Didi may want to say or do next.
class SuggestionPill extends StatelessWidget {
  const SuggestionPill({
    required this.label,
    required this.onTap,
    this.accessibleLabel,
    super.key,
  });

  final String label;
  final String? accessibleLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tappable(
      onTap: onTap,
      label: accessibleLabel ?? label,
      color: colors.floating,
      corners: Corners.pill,
      shadows: Shadows.floating,
      border: BorderSide(color: colors.line),
      child: Container(
        constraints: const BoxConstraints(
          minHeight: touchTarget,
          maxWidth: 290,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
