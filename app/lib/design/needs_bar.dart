import 'package:foreman_app/design/fold.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// What waits for Didi, in one bar that floats over the top of the chat and opens in place.
class NeedsBar extends StatefulWidget {
  const NeedsBar({required this.waiting, required this.works, super.key});

  /// Whose work it is, each persona once.
  final List<Persona> waiting;

  /// A row for each piece of work.
  final List<Widget> works;

  @override
  State<NeedsBar> createState() => _NeedsBarState();
}

class _NeedsBarState extends State<NeedsBar> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final NeedsBar(:waiting, :works) = widget;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.s3,
        Space.s1,
        Space.s3,
        Space.s2,
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: Corners.card,
          boxShadow: Shadows.floating,
        ),
        child: Material(
          color: colors.soft,
          borderRadius: Corners.card,
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tappable(
                onTap: () => setState(() => _isOpen = !_isOpen),
                expanded: _isOpen,
                corners: Corners.card,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: Space.s2,
                  ),
                  child: Row(
                    spacing: 10,
                    children: [
                      PersonaStack(waiting, edge: colors.soft),
                      Expanded(
                        child: Text(
                          works.length == 1
                              ? '1 needs you'
                              : '${works.length} need you',
                          style: context.text.labelLarge,
                        ),
                      ),
                      LineIcon(
                        LineIcons.chevron,
                        flipped: _isOpen,
                        color: colors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
              Flexible(
                child: Fold(
                  isOpen: _isOpen,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      Space.s2,
                      0,
                      Space.s2,
                      Space.s2,
                    ),
                    child: Column(spacing: Space.s2, children: works),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
