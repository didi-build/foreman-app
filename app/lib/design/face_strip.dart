import 'dart:math' as math;

import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// Everyone's face with their name under it. A tap chooses one, and a tap on the chosen one lets
/// go of it. The faces share the width in even rows, so a new persona or large text makes one more.
class FaceStrip extends StatelessWidget {
  const FaceStrip(
    this.personas, {
    required this.chosen,
    required this.onChoose,
    super.key,
  });

  final List<Persona> personas;
  final Persona? chosen;
  final ValueChanged<Persona?> onChoose;

  /// What the longest name takes at the usual text size.
  static const double _narrowest = 57;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final narrowest = MediaQuery.textScalerOf(context).scale(_narrowest);
      final fits = math.max(1, constraints.maxWidth ~/ narrowest);
      final rows = (personas.length / fits).ceil();
      final perRow = (personas.length / math.max(1, rows)).ceil();
      return Wrap(
        alignment: WrapAlignment.center,
        runSpacing: Space.s2,
        children: [
          for (final persona in personas)
            SizedBox(
              width: (constraints.maxWidth / perRow).floorToDouble(),
              child: _Face(
                persona,
                isChosen: persona == chosen,
                onTap: () => onChoose(persona == chosen ? null : persona),
              ),
            ),
        ],
      );
    },
  );
}

class _Face extends StatelessWidget {
  const _Face(this.persona, {required this.isChosen, required this.onTap});

  final Persona persona;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tappable(
      onTap: onTap,
      selected: isChosen,
      color: isChosen ? colors.bubble(persona) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s2),
        child: Column(
          spacing: Space.s1,
          children: [
            PersonaAvatar(persona, size: PersonaAvatarSize.asking),
            Text(
              persona.displayName,
              maxLines: 1,
              softWrap: false,
              style: context.text.labelSmall!.copyWith(
                color: colors.ink(persona),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
