import 'package:flutter/foundation.dart';
import 'package:foreman_app/platform/updates/app_release.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';

/// What the update notice shows.
sealed class UpdateState {
  const UpdateState();
}

/// Nothing to show: the app is the newest version, or Didi chose "Later".
class NoUpdate extends UpdateState {
  const NoUpdate();
}

class UpdateReady extends UpdateState {
  const UpdateReady(this.release, {required this.installsOver, this.failure});

  final AppRelease release;
  final bool installsOver;

  /// Why the last try did not work, when there was one.
  final UpdateFailureReason? failure;
}

class UpdateDownloading extends UpdateState {
  const UpdateDownloading(this.release, this.progress);

  final AppRelease release;
  final double progress;
}

/// Looks for a newer version when the app opens and when Didi comes back to it, and installs it
/// when asked. It never downloads anything by itself.
class UpdateController extends ChangeNotifier {
  UpdateController(this._updates, {this._now = DateTime.now});

  /// Coming back to the app does not ask GitHub again within this time.
  static const pause = Duration(minutes: 15);

  final AppUpdates? _updates;
  final DateTime Function() _now;

  DateTime? _lastCheck;
  int? _postponed;
  bool _disposed = false;

  UpdateState get state => _state;
  UpdateState _state = const NoUpdate();

  Future<void> check() async {
    final updates = _updates;
    final now = _now();
    if (updates == null || _state is UpdateDownloading) return;
    if (_lastCheck case final last? when now.difference(last) < pause) return;
    _lastCheck = now;
    try {
      final release = await updates.newer();
      if (release == null || release.build == _postponed) return;
      final installsOver = await updates.installsOver(release);
      if (_state is! UpdateDownloading) {
        _show(UpdateReady(release, installsOver: installsOver));
      }
    } on Exception catch (error) {
      // With no signal there is nothing to offer. The next time the app opens tries again.
      debugPrint('Looking for a new version failed: $error');
      _lastCheck = null;
    }
  }

  Future<void> install() async {
    final updates = _updates;
    final ready = _state;
    if (updates == null || ready is! UpdateReady) return;
    final release = ready.release;
    if (!ready.installsOver) return updates.openInBrowser(release);

    _show(UpdateDownloading(release, 0));
    UpdateFailureReason? failure;
    try {
      await updates.install(
        release,
        onProgress: (progress) => _show(UpdateDownloading(release, progress)),
      );
    } on UpdateFailure catch (error) {
      failure = error.reason;
    }
    // Android's install screen is open now. If Didi closes it, the offer is still here.
    _show(UpdateReady(release, installsOver: true, failure: failure));
  }

  /// Hides this version until the app starts again. A newer one still shows.
  void later() {
    if (_state case UpdateReady(:final release)) {
      _postponed = release.build;
      _show(const NoUpdate());
    }
  }

  void _show(UpdateState state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
