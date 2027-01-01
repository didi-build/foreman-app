import 'package:foreman_app/screens/drawing_picture.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:material_ui/material_ui.dart';

/// What every page can reach: Foreman, the way to a page outside the app, and a closed frame.
class ClientScope extends InheritedWidget {
  const ClientScope({
    required this.client,
    required this.openPage,
    required this.closedFrame,
    required super.child,
    super.key,
  });

  final ForemanClient client;
  final Future<void> Function(Uri page) openPage;
  final ClosedFrame closedFrame;

  static ClientScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClientScope>()!;

  @override
  bool updateShouldNotify(ClientScope oldWidget) =>
      client != oldWidget.client ||
      openPage != oldWidget.openPage ||
      closedFrame != oldWidget.closedFrame;
}
