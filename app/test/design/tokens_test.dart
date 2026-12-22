// Seam: the colour rules of design/BRIEF.md section 9 (unit).
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';

double contrast(Color a, Color b) {
  final lights = [a.computeLuminance(), b.computeLuminance()];
  return (lights.reduce(math.max) + 0.05) / (lights.reduce(math.min) + 0.05);
}

void main() {
  for (final (name, colors) in [
    ('light', ForemanColors.light),
    ('dark', ForemanColors.dark),
  ]) {
    group('$name colours', () {
      final surfaces = {
        'page': colors.page,
        'soft': colors.soft,
        'card': colors.card,
        'floating': colors.floating,
      };

      test('text reads at 4.5:1 on every surface', () {
        final inks = {
          'text': colors.text,
          'muted': colors.textMuted,
          'warning': colors.warning,
          'problem': colors.problem,
          for (final persona in Persona.values)
            persona.name: colors.ink(persona),
        };
        for (final MapEntry(key: surface, value: background)
            in surfaces.entries) {
          for (final MapEntry(key: ink, value: color) in inks.entries) {
            expect(
              contrast(color, background),
              greaterThanOrEqualTo(4.5),
              reason: '$ink on $surface',
            );
          }
        }
        expect(
          contrast(colors.onAction, colors.action),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('text reads at 4.5:1 in every persona\'s bubble', () {
        for (final persona in Persona.values) {
          expect(
            contrast(colors.text, colors.bubble(persona)),
            greaterThanOrEqualTo(4.5),
            reason: persona.name,
          );
        }
      });

      test(
        'the outline of a control reads at 3:1 on the page and on cards',
        () {
          expect(
            contrast(colors.control, colors.page),
            greaterThanOrEqualTo(3),
          );
          expect(
            contrast(colors.control, colors.card),
            greaterThanOrEqualTo(3),
          );
        },
      );
    });
  }
}
