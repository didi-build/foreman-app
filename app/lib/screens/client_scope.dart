import 'package:foreman_app/workspace/client.dart';
import 'package:material_ui/material_ui.dart';

/// What the menu needs on every page: Foreman, and the way to a page outside the app.
class ClientScope extends InheritedWidget {
  const ClientScope({
    required this.client,
    required this.openPage,
    required super.child,
    super.key,
  });

  final ForemanClient client;
  final Future<void> Function(Uri page) openPage;

  static ClientScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClientScope>()!;

  @override
  bool updateShouldNotify(ClientScope oldWidget) =>
      client != oldWidget.client || openPage != oldWidget.openPage;
}
