import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A short aside: what a page does not cover, or that this is a sample.
class QuietNote extends StatelessWidget {
  const QuietNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: colors.line, width: 3)),
      ),
      child: Text(
        text,
        style: context.text.bodySmall!.copyWith(color: colors.textMuted),
      ),
    );
  }
}
