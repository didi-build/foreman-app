import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/client_scope.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a page that a model wrote, closed off from the app. [shown] is all it is told. It calls
/// [onBroken] when the page ended by itself.
typedef ClosedFrame = Widget Function(
  String page,
  Map<String, String> shown,
  VoidCallback onBroken,
);

/// The live picture of a drawing. It asks Foreman for the page once.
class DrawingPicture extends StatefulWidget {
  const DrawingPicture({
    required this.conversationId,
    required this.messageId,
    required this.choices,
    required this.label,
    super.key,
  });

  final String conversationId;
  final String messageId;

  /// What is on for each part, by index.
  final List<int> choices;

  /// What a screen reader says for it.
  final String label;

  @override
  State<DrawingPicture> createState() => _DrawingPictureState();
}

class _DrawingPictureState extends State<DrawingPicture> {
  late final ForemanClient _client = ClientScope.of(context).client;
  late Future<String> _page = _read();
  bool _isBroken = false;

  Future<String> _read() =>
      _client.readDrawing(widget.conversationId, widget.messageId);

  void _readAgain() {
    final page = _read();
    setState(() {
      _page = page;
      _isBroken = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final closedFrame = ClientScope.of(context).closedFrame;
    return FutureBuilder(
      future: _page,
      builder: (context, read) {
        if (read.connectionState != ConnectionState.done) {
          return const SizedBox.expand();
        }
        return switch (_isBroken ? null : read.data) {
          null => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'The picture did not load.',
                  style: context.text.bodyMedium,
                ),
                TextButton(
                  onPressed: _readAgain,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
          final page => Semantics(
            container: true,
            image: true,
            label: widget.label,
            excludeSemantics: true,
            child: closedFrame(page, {
              'theme': context.colors.brightness.name,
              for (final (index, choice) in widget.choices.indexed)
                'part-${index + 1}': '${choice + 1}',
            }, () => setState(() => _isBroken = true)),
          ),
        };
      },
    );
  }
}
