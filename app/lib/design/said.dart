import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// A persona's words on a card, beside their face.
class Said extends StatelessWidget {
  const Said(this.persona, this.text, {super.key});

  final Persona persona;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 9,
      children: [
        PersonaAvatar(persona, size: PersonaAvatarSize.small),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(text, semanticsLabel: '${persona.displayName}: $text'),
          ),
        ),
      ],
    );
  }
}
