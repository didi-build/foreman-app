// Seam: every character beside its name, drawn on the page (image).
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

import '../support/screen_images.dart';

void main() {
  for (final (name, brightness, colors) in [
    ('light', Brightness.light, ForemanColors.light),
    ('dark', Brightness.dark, ForemanColors.dark),
  ]) {
    testWidgets('the characters in $name', (tester) async {
      usePhone(tester, brightness: brightness);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: foremanTheme(colors),
          home: Scaffold(
            body: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final persona in Persona.values)
                  Container(
                    color: colors.bubble(persona),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      spacing: 16,
                      children: [
                        PersonaAvatar(persona, size: PersonaAvatarSize.large),
                        PersonaAvatar(persona, size: PersonaAvatarSize.tiny),
                        Text(
                          persona.displayName,
                          style: TextStyle(color: colors.ink(persona)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await expectScreen(tester, 'characters-$name');
    });
  }
}
