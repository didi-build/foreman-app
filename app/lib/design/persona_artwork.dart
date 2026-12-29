import 'package:foreman_app/design/svg_path.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// The side of the square every character is drawn in.
const double artworkSize = 48;

/// The eyes, the smiles and Quality's mouth.
const faceColor = Color(0xFF26190F);

@immutable
class ArtworkShape {
  const ArtworkShape(this.path, this.paint);

  final Path path;
  final Paint paint;
}

/// One character: a body, a face and an accessory, painted in order, with the eyes on top so they
/// can blink. The team is all of them in one picture.
@immutable
class PersonaArtwork {
  const PersonaArtwork({
    required this.shapes,
    required this.eyes,
    this.eyeSize = 5.2,
  });

  final List<ArtworkShape> shapes;
  final List<Offset> eyes;
  final double eyeSize;
}

ArtworkShape _fill(String data, int color) =>
    ArtworkShape(svgPath(data), Paint()..color = Color(color));

ArtworkShape _bar(Rect rect, double radius, int color) => ArtworkShape(
  Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius))),
  Paint()..color = Color(color),
);

ArtworkShape _dot(Offset center, double radius, int color) => ArtworkShape(
  Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
  Paint()..color = Color(color),
);

ArtworkShape _line(Path path, double width, Color color) => ArtworkShape(
  path,
  Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width,
);

ArtworkShape _smile(double x, double y, {double width = 4}) => _line(
  svgPath('M${x - width} ${y}q$width $width ${width * 2} 0'),
  2,
  faceColor,
);

ArtworkShape _lens(Offset center) => _dot(center, 6.6, 0xFFFFFFFF);

ArtworkShape _lensRim(Offset center) => _line(
  Path()..addOval(Rect.fromCircle(center: center, radius: 6.6)),
  2.4,
  const Color(0xFF0F5A33),
);

/// How much of the square each of the team's four faces takes. They overlap a little.
const double _teamFace = 0.54;

/// Four of the personas, two over two. A fifth face would be too small to tell apart.
PersonaArtwork _together(List<PersonaArtwork> four) {
  const step = artworkSize * (1 - _teamFace);
  final places = [
    for (final (index, artwork) in four.indexed)
      (artwork: artwork, corner: Offset(index % 2 * step, index ~/ 2 * step)),
  ];
  return PersonaArtwork(
    shapes: [
      for (final (:artwork, :corner) in places)
        for (final ArtworkShape(:path, :paint) in artwork.shapes)
          ArtworkShape(
            path.transform(
              (Matrix4.translationValues(
                corner.dx,
                corner.dy,
                0,
              )..scaleByDouble(_teamFace, _teamFace, 1, 1)).storage,
            ),
            Paint.from(paint)..strokeWidth = paint.strokeWidth * _teamFace,
          ),
    ],
    eyes: [
      for (final (:artwork, :corner) in places)
        for (final eye in artwork.eyes) corner + eye * _teamFace,
    ],
    eyeSize: four.first.eyeSize * _teamFace,
  );
}

final Map<Persona, PersonaArtwork> personaArtwork = {
  ..._characters,
  Persona.team: _together([
    for (final persona in const [
      Persona.product,
      Persona.designer,
      Persona.developer,
      Persona.quality,
    ])
      _characters[persona]!,
  ]),
};

final Map<Persona, PersonaArtwork> _characters = {
  Persona.foreman: PersonaArtwork(
    shapes: [
      _fill(
        'M8 30C7 18 14 12 24 12s18 6 17 18c-1 11-6 15-17 15S9 41 8 30Z',
        0xFFFFC233,
      ),
      _smile(24, 35),
      _fill('M9 23C9 12 15 5 24 5s15 7 15 18Z', 0xFFFF7B2E),
      _bar(const Rect.fromLTWH(5, 20.5, 38, 5), 2.5, 0xFFE4601A),
      _bar(const Rect.fromLTWH(21, 4, 6, 15), 3, 0xFFFFB27F),
    ],
    eyes: const [Offset(18, 30), Offset(30, 30)],
  ),
  Persona.product: PersonaArtwork(
    shapes: [
      _fill(
        'M24 8c6-3 10 1 11 5 6 1 9 6 7 11 3 5 1 11-5 13-2 6-9 7-13 4-5 3-11 1-13-4-6-2-8-8-5-13'
        '-2-5 1-10 7-11 1-4 6-8 11-5Z',
        0xFFFF8A5C,
      ),
      _smile(24, 30, width: 5),
      _fill(
        'M24 9c0-4 2-7 7-8 0 5-3 8-7 8Zm0 0c0-3-2-5-6-6 0 4 2 6 6 6Z',
        0xFF3FAE62,
      ),
    ],
    eyes: const [Offset(18, 25), Offset(30, 25)],
  ),
  Persona.designer: PersonaArtwork(
    shapes: [
      _fill(
        'M24 9c11 0 14 9 16 18 2 11-4 18-9 17-3-1-4-3-7-3s-4 2-7 3c-6 1-11-6-9-17C10 18 13 9 24 9Z',
        0xFFF58BD0,
      ),
      _dot(const Offset(14, 31), 2.6, 0xB3FF5FAE),
      _dot(const Offset(34, 31), 2.6, 0xB3FF5FAE),
      _smile(24, 31, width: 3),
      _fill('M8 15C8 7 17 3 27 4c9 1 14 5 13 9-7 4-22 6-32 2Z', 0xFF7B3FE4),
      _line(svgPath('M26 5l2-4'), 3, const Color(0xFF7B3FE4)),
    ],
    eyes: const [Offset(18, 26), Offset(30, 26)],
  ),
  Persona.developer: PersonaArtwork(
    shapes: [
      _fill(
        'M14 11h20c6 0 8 4 8 10v12c0 8-3 11-10 11H16C9 44 6 41 6 33V21c0-6 2-10 8-10Z',
        0xFF6AA2FF,
      ),
      _bar(const Rect.fromLTWH(11, 20, 26, 13), 6.5, 0xFFFFFFFF),
      _smile(24, 37, width: 3),
      _line(
        svgPath('M6 25C5 9 14 4 24 4s19 5 18 21'),
        3.4,
        const Color(0xFF22409A),
      ),
      _bar(const Rect.fromLTWH(2, 20, 7, 13), 3.5, 0xFF22409A),
      _bar(const Rect.fromLTWH(39, 20, 7, 13), 3.5, 0xFF22409A),
    ],
    eyes: const [Offset(18, 26.5), Offset(30, 26.5)],
  ),
  Persona.quality: PersonaArtwork(
    shapes: [
      _fill(
        'M24 4c5 0 7 6 11 13 4 8 8 13 5 20-2 5-8 8-16 8S10 42 8 37c-3-7 1-12 5-20C17 10 19 4 24 4Z',
        0xFF4FCF86,
      ),
      _lens(const Offset(17, 26)),
      _lensRim(const Offset(17, 26)),
      _lens(const Offset(31, 26)),
      _lensRim(const Offset(31, 26)),
      _line(svgPath('M20 37h8'), 2, faceColor),
    ],
    eyes: const [Offset(17.6, 26), Offset(30.4, 26)],
  ),
  Persona.platform: PersonaArtwork(
    shapes: [
      _fill(
        'M24 7c10 0 17 6 18 16 1 8 2 12 1 16-1 4-5 5-19 5S6 43 5 39c-1-4 0-8 1-16C7 13 14 7 24 7Z',
        0xFF35C4CF,
      ),
      _smile(24, 27),
      _fill(
        'M4.7 33.5c12 2.5 26.6 2.5 38.6 0l0.1 5.5c-12 2.5-26.8 2.5-38.8 0Z',
        0xFF0E6570,
      ),
      _bar(const Rect.fromLTWH(19.5, 33, 9, 8.5), 2.5, 0xFFFFD27A),
      _line(svgPath('M12 40.5l0-9'), 3, const Color(0xFFD9E3E6)),
      _line(svgPath('M36 40.5l0-8'), 3.4, const Color(0xFFFF9A5C)),
    ],
    eyes: const [Offset(18, 21), Offset(30, 21)],
  ),
};
