import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// For a link to something that is gone.
class MissingPage extends StatelessWidget {
  const MissingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(Space.s4),
        children: [
          SurfaceCard(
            children: [
              Semantics(
                header: true,
                child: Text(
                  'There is nothing here',
                  style: context.text.titleMedium,
                ),
              ),
              Text(
                'It may have been finished or removed.',
                style: context.text.bodyLarge!.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ],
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
