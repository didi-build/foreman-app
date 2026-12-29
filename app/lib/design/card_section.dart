import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A part of a card under its own heading.
class CardSection extends StatelessWidget {
  const CardSection(this.title, this.children, {super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.text.labelMedium!.copyWith(
              color: context.colors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}
