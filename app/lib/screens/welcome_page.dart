import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for the main chat until it is built: the five characters and what comes next.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.s5),
        child: Column(
          spacing: Space.s5,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Space.s4,
              runSpacing: Space.s4,
              children: [
                for (final persona in Persona.values) _Member(persona),
              ],
            ),
            Text(
              'The team is moving in',
              textAlign: TextAlign.center,
              style: context.text.headlineSmall,
            ),
            Text(
              'The chat comes next. This app tells you when a new version is ready.',
              textAlign: TextAlign.center,
              style: context.text.bodyLarge!.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Member extends StatelessWidget {
  const _Member(this.persona);

  final Persona persona;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: Space.s2,
      children: [
        PersonaAvatar(persona, size: PersonaAvatarSize.large),
        Text(
          persona.displayName,
          style: context.text.labelLarge!.copyWith(
            color: context.colors.ink(persona),
          ),
        ),
      ],
    );
  }
}
