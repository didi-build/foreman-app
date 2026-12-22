import 'package:foreman_app/screens/welcome_frame.dart';
import 'package:material_ui/material_ui.dart';

/// Shown until the first answer from Foreman. The app keeps trying by itself.
class OpeningPage extends StatelessWidget {
  const OpeningPage({required this.isUnreachable, super.key});

  final bool isUnreachable;

  @override
  Widget build(BuildContext context) => isUnreachable
      ? const WelcomeFrame(
          title: 'Foreman does not answer',
          text: 'Check your connection. The app keeps trying.',
        )
      : const WelcomeFrame(title: 'Foreman', text: 'Opening your projects');
}
