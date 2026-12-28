import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// How a box to write in looks.
InputDecoration fieldLook(
  BuildContext context, {
  required String hint,
  int hintLines = 1,
  double corner = 24,
}) {
  final colors = context.colors;
  OutlineInputBorder edge(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(corner)),
    borderSide: BorderSide(color: color, width: width),
  );
  return InputDecoration(
    hintText: hint,
    hintMaxLines: hintLines,
    hintStyle: context.text.bodyLarge!.copyWith(color: colors.textMuted),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: Space.s4,
      vertical: Space.s3,
    ),
    enabledBorder: edge(colors.control, 1.5),
    focusedBorder: edge(colors.text, 2),
  );
}
