import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/app_page.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// Foreman alone in the middle, for the moments with nothing else to show.
class WelcomeFrame extends StatelessWidget {
  const WelcomeFrame({
    required this.title,
    required this.text,
    this.below = const [],
    super.key,
  });

  final String title;
  final String text;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.s6),
          child: Column(
            spacing: Space.s3,
            children: [
              const PersonaAvatar(
                Persona.foreman,
                size: PersonaAvatarSize.large,
              ),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.text.headlineSmall,
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge!.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ),
              ...below,
            ],
          ),
        ),
      ),
    );
  }
}
