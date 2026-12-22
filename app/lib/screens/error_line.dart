import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Why Didi's last tap did nothing.
class ErrorLine extends StatelessWidget {
  const ErrorLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.s4,
          vertical: Space.s2,
        ),
        child: Text(
          text,
          style: context.text.labelLarge!.copyWith(
            color: context.colors.problem,
          ),
        ),
      ),
    );
  }
}
