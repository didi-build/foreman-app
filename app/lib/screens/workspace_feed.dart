import 'package:flutter/foundation.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/types.dart';

/// Everything the screens show, as the client last said it.
class WorkspaceFeed extends ChangeNotifier {
  WorkspaceFeed(ForemanClient client) {
    _stop = client.follow(
      (workspace) {
        _workspace = workspace;
        notifyListeners();
      },
      onTrouble: (trouble) {
        _trouble = trouble;
        notifyListeners();
      },
    );
  }

  late final void Function() _stop;
  Workspace? _workspace;
  Trouble? _trouble;

  /// Null until the first answer.
  Workspace? get workspace => _workspace;

  /// Null while everything works.
  Trouble? get trouble => _trouble;

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
