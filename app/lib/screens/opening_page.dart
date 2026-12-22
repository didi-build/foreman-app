import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// Shown until the first answer from Foreman. The app keeps trying by itself.
class OpeningPage extends StatelessWidget {
  const OpeningPage({required this.isUnreachable, super.key});

  final bool isUnreachable;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.s6),
        child: Column(
          spacing: Space.s3,
          children: [
            const PersonaAvatar(Persona.foreman, size: PersonaAvatarSize.large),
            Semantics(
              header: true,
              child: Text(
                isUnreachable ? 'Foreman does not answer' : 'Foreman',
                textAlign: TextAlign.center,
                style: context.text.headlineSmall,
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                isUnreachable
                    ? 'Check your connection. The app keeps trying.'
                    : 'Opening your projects',
                textAlign: TextAlign.center,
                style: context.text.bodyLarge!.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
