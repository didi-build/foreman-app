import 'package:flutter/widgets.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/types.dart';

/// Everything the screens show, as the client last said it. It follows the client only while the
/// app is on screen.
class WorkspaceFeed extends ChangeNotifier {
  WorkspaceFeed(this._client) {
    _lifecycle = AppLifecycleListener(onHide: _pause, onShow: _follow);
    _follow();
  }

  final ForemanClient _client;
  late final AppLifecycleListener _lifecycle;
  void Function()? _stop;
  Workspace? _workspace;
  Trouble? _trouble;

  /// Null until the first answer, and while signed out.
  Workspace? get workspace => _workspace;

  /// Null while everything works.
  Trouble? get trouble => _trouble;

  bool get isSignedOut => switch (_trouble) {
    Trouble.signedOut || Trouble.signInFailed => true,
    Trouble.unreachable || null => false,
  };

  void _follow() {
    _stop ??= _client.follow(
      (workspace) {
        _workspace = workspace;
        notifyListeners();
      },
      onTrouble: (trouble) {
        _trouble = trouble;
        if (isSignedOut) _workspace = null;
        notifyListeners();
      },
    );
  }

  void _pause() {
    _stop?.call();
    _stop = null;
  }

  @override
  void dispose() {
    _pause();
    _lifecycle.dispose();
    super.dispose();
  }
}
