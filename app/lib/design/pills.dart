import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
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
  Widget build(BuildContext context) => _Pill(
    onTap: onTap,
    accessibleLabel: accessibleLabel ?? label,
    label: label,
  );
}

/// An open thread: its team and its title, with a strong edge when it needs Didi.
class ThreadPill extends StatelessWidget {
  const ThreadPill({
    required this.title,
    required this.team,
    required this.needsDidi,
    required this.onTap,
    super.key,
  });

  final String title;
  final List<Persona> team;
  final bool needsDidi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Pill(
    onTap: onTap,
    accessibleLabel: 'Open thread: $title${needsDidi ? ', needs you' : ''}',
    label: title,
    strong: needsDidi,
    leading: PersonaStack(
      team.isEmpty ? const [Persona.foreman] : team,
      edge: context.colors.floating,
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.onTap,
    required this.accessibleLabel,
    required this.label,
    this.strong = false,
    this.leading,
  });

  final VoidCallback onTap;
  final String accessibleLabel;
  final String label;
  final bool strong;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tappable(
      onTap: onTap,
      label: accessibleLabel,
      color: colors.floating,
      corners: Corners.pill,
      shadows: Shadows.floating,
      border: strong
          ? BorderSide(color: colors.action, width: 2)
          : BorderSide(color: colors.line),
      child: Container(
        constraints: const BoxConstraints(
          minHeight: touchTarget,
          maxWidth: 290,
        ),
        padding: EdgeInsets.only(left: leading == null ? 15 : 7, right: 15),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 7,
          children: [
            ?leading,
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium!.copyWith(
                  fontWeight: strong ? FontWeight.w700 : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
