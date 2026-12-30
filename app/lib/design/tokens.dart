import 'package:foreman_app/workspace/personas.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of design/BRIEF.md section 4, one set for light and one for dark.
///
/// The page stays calm and the colour comes from the personas: [ink] is a persona's text colour,
/// at least 4.5:1 on every surface, and [tint] colours their card edges and progress.
@immutable
class ForemanColors extends ThemeExtension<ForemanColors> {
  const ForemanColors._({
    required this.brightness,
    required this.page,
    required this.soft,
    required this.card,
    required this.floating,
    required this.line,
    required this.control,
    required this.text,
    required this.textMuted,
    required this.action,
    required this.onAction,
    required this.switchOn,
    required this.warning,
    required this.problem,
    required this.chartColors,
    required this._bubbleTint,
    required this._inks,
  });

  static const light = ForemanColors._(
    brightness: Brightness.light,
    page: Color(0xFFFFFDFB),
    soft: Color(0xFFF4F0EE),
    card: Color(0xFFFFFFFF),
    floating: Color(0xFFFFFFFF),
    line: Color(0xFFE9E2DF),
    control: Color(0xFF8B8086),
    text: Color(0xFF231C22),
    textMuted: Color(0xFF6B6169),
    action: Color(0xFF231C22),
    onAction: Color(0xFFFFFFFF),
    switchOn: Color(0xFF13733A),
    warning: Color(0xFF8A4B00),
    problem: Color(0xFFB3261E),
    chartColors: [Color(0xFF257DE0), Color(0xFF00907A), Color(0xFFD9560F)],
    bubbleTint: 0.3,
    inks: {
      Persona.foreman: Color(0xFF7A5200),
      Persona.product: Color(0xFFA34A06),
      Persona.designer: Color(0xFFB3195D),
      Persona.developer: Color(0xFF1D4FD8),
      Persona.quality: Color(0xFF13733A),
      Persona.platform: Color(0xFF0B6870),
      Persona.team: Color(0xFF5F5480),
    },
  );

  static const dark = ForemanColors._(
    brightness: Brightness.dark,
    page: Color(0xFF151315),
    soft: Color(0xFF262326),
    card: Color(0xFF1F1C1F),
    floating: Color(0xFF2C282C),
    line: Color(0xFF3A353A),
    control: Color(0xFF7D747A),
    text: Color(0xFFF7F1F4),
    textMuted: Color(0xFFADA3AA),
    action: Color(0xFFF7F1F4),
    onAction: Color(0xFF231C22),
    switchOn: Color(0xFF2F9E5B),
    warning: Color(0xFFFFC163),
    problem: Color(0xFFFF9B93),
    chartColors: [Color(0xFF338CED), Color(0xFF00A888), Color(0xFFE76624)],
    bubbleTint: 0.2,
    inks: {
      Persona.foreman: Color(0xFFFFC848),
      Persona.product: Color(0xFFF7A75F),
      Persona.designer: Color(0xFFFF8DBD),
      Persona.developer: Color(0xFF93B4FF),
      Persona.quality: Color(0xFF74D699),
      Persona.platform: Color(0xFF6FD6DE),
      Persona.team: Color(0xFFC3B8E6),
    },
  );

  static const _tints = {
    Persona.foreman: Color(0xFFFFC233),
    Persona.product: Color(0xFFFF8A5C),
    Persona.designer: Color(0xFFF58BD0),
    Persona.developer: Color(0xFF6AA2FF),
    Persona.quality: Color(0xFF4FCF86),
    Persona.platform: Color(0xFF35C4CF),
    Persona.team: Color(0xFFB3A6DC),
  };

  /// The focus ring, the same in both.
  static const focus = Color(0xFF3B82F6);

  /// The one large tile for what is broken, and the text on it, the same in both.
  static const alarm = Color(0xFFFF9B93);
  static const onAlarm = Color(0xFF231C22);

  /// What dims the page behind the menu, the same in both.
  static const scrim = Color(0x77000000);

  final Brightness brightness;
  final Color page;
  final Color soft;
  final Color card;
  final Color floating;
  final Color line;
  final Color control;
  final Color text;
  final Color textMuted;
  final Color action;
  final Color onAction;
  final Color switchOn;
  final Color warning;
  final Color problem;

  /// The named parts of a chart, in this order. They are not a persona's colours.
  final List<Color> chartColors;
  final double _bubbleTint;
  final Map<Persona, Color> _inks;

  /// Everything in a chart that has no colour of its own.
  Color get chartRest => control;

  Color ink(Persona persona) => _inks[persona]!;

  Color tint(Persona persona) => _tints[persona]!;

  /// A persona's message bubble: their tint mixed into the card colour.
  Color bubble(Persona persona) =>
      Color.lerp(card, tint(persona), _bubbleTint)!;

  /// The edge of a card about a persona's work.
  Color edge(Persona persona) => Color.lerp(card, tint(persona), 0.65)!;

  @override
  ForemanColors copyWith() => this;

  /// The two sets are never mixed: a change of theme is a cut, not a fade.
  @override
  ForemanColors lerp(ForemanColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Spacing, on a base of 4 pixels.
abstract final class Space {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 28;
}

abstract final class Corners {
  static const large = BorderRadius.all(Radius.circular(24));
  static const card = BorderRadius.all(Radius.circular(18));
  static const small = BorderRadius.all(Radius.circular(14));
  static const pill = BorderRadius.all(Radius.circular(22));
}

/// The soft shadows that lift a surface off the page.
abstract final class Shadows {
  static const card = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 6), blurRadius: 18),
  ];
  static const floating = [
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 2), blurRadius: 10),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 2),
  ];
}

/// How things that change move. Flutter shortens this by itself when Didi's phone asks for less
/// motion.
abstract final class Motion {
  static const quick = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 500);
  static const ease = Cubic(0.2, 0.8, 0.2, 1);
}

/// The smallest side of anything Didi can tap.
const double touchTarget = 44;

abstract final class FontSizes {
  static const double tiny = 12;
  static const double small = 14;
  static const double label = 15;
  static const double body = 16;
  static const double heading = 18;
  static const double figure = 24;
  static const double alarm = 27;
}

const _fontFamily = 'Nunito';
const _fontFallback = ['NunitoExt'];

/// The app's theme in one brightness.
ThemeData foremanTheme(ForemanColors colors) {
  TextStyle style(double size, {FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: _fontFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: size,
        fontWeight: weight,
        height: 1.45,
        letterSpacing: 0,
        color: colors.text,
      );

  final button = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(touchTarget, 46)),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: Corners.small),
    ),
    side: _focusRing(BorderSide.none),
  );

  return ThemeData(
    brightness: colors.brightness,
    fontFamily: _fontFamily,
    fontFamilyFallback: _fontFallback,
    scaffoldBackgroundColor: colors.page,
    splashFactory: NoSplash.splashFactory,
    // The same sizes in a browser on a computer as on the phone.
    visualDensity: VisualDensity.standard,
    colorScheme: ColorScheme(
      brightness: colors.brightness,
      primary: colors.action,
      onPrimary: colors.onAction,
      secondary: colors.action,
      onSecondary: colors.onAction,
      error: colors.problem,
      onError: colors.page,
      surface: colors.page,
      onSurface: colors.text,
      outline: colors.control,
      outlineVariant: colors.line,
    ),
    textTheme: TextTheme(
      headlineSmall: style(FontSizes.figure, weight: FontWeight.w800),
      titleMedium: style(FontSizes.heading, weight: FontWeight.w800),
      bodyLarge: style(FontSizes.body),
      bodyMedium: style(FontSizes.body),
      bodySmall: style(FontSizes.small),
      labelMedium: style(FontSizes.label),
      labelLarge: style(FontSizes.body, weight: FontWeight.w700),
      labelSmall: style(FontSizes.tiny),
    ),
    filledButtonTheme: FilledButtonThemeData(style: button),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button.copyWith(
        foregroundColor: WidgetStatePropertyAll(colors.text),
        side: _focusRing(BorderSide(color: colors.control, width: 1.5)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: button),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.switchOn
            : colors.control,
      ),
      trackOutlineColor: _focusRingColor,
      // The same size of thumb on and off.
      thumbIcon: const WidgetStatePropertyAll(Icon(null)),
    ),
    extensions: [colors],
  );
}

WidgetStateProperty<BorderSide> _focusRing(BorderSide otherwise) =>
    WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? const BorderSide(color: ForemanColors.focus, width: 3)
          : otherwise,
    );

final _focusRingColor = WidgetStateProperty.resolveWith(
  (states) => states.contains(WidgetState.focused)
      ? ForemanColors.focus
      : Colors.transparent,
);

extension ForemanThemeContext on BuildContext {
  ForemanColors get colors => Theme.of(this).extension<ForemanColors>()!;

  TextTheme get text => Theme.of(this).textTheme;
}
