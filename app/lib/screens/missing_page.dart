import 'package:foreman_app/design/empty_card.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/app_page.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// For a link to something that is gone.
class MissingPage extends StatelessWidget {
  const MissingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      body: ListView(
        padding: const EdgeInsets.all(Space.s4),
        children: [
          const EmptyCard(
            title: 'There is nothing here',
            text: 'It may have been finished or removed.',
          ),
          const SizedBox(height: Space.s3),
          FilledButton(
            onPressed: () => context.go(Paths.chat),
            child: const Text('Open the chat'),
          ),
        ],
      ),
    );
  }
}
