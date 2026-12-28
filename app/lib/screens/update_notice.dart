import 'dart:async';

import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/notice_pill.dart';
import 'package:foreman_app/design/page_header.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:foreman_app/platform/updates/update_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Looks for a newer version when the app opens and when Didi comes back to it, and gives what it
/// finds to every [UpdateNotice] below.
class UpdateWatch extends StatefulWidget {
  const UpdateWatch({required this.controller, required this.child, super.key});

  final UpdateController controller;
  final Widget child;

  @override
  State<UpdateWatch> createState() => _UpdateWatchState();
}

class _UpdateWatchState extends State<UpdateWatch> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    _check();
  }

  void _check() => unawaited(widget.controller.check());

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _UpdateScope(notifier: widget.controller, child: widget.child);
}

class _UpdateScope extends InheritedNotifier<UpdateController> {
  const _UpdateScope({
    required UpdateController super.notifier,
    required super.child,
  });

  static UpdateController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_UpdateScope>()!.notifier!;
}

/// A slim pill over the page's header when a newer version is ready. One tap downloads and
/// installs it. It keeps clear of the header's button, and what it does not cover takes taps.
class UpdateNotice extends StatelessWidget {
  const UpdateNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = _UpdateScope.of(context);
    final pill = _pill(controller);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PageHeader.startWidth + Space.s2,
        6,
        Space.s3,
        0,
      ),
      child: AnimatedSwitcher(
        duration: Motion.quick,
        switchInCurve: Motion.ease,
        child: pill == null
            ? const SizedBox.shrink()
            : Align(
                alignment: Alignment.centerRight,
                heightFactor: 1,
                child: pill,
              ),
      ),
    );
  }

  static NoticePill? _pill(UpdateController controller) =>
      switch (controller.state) {
        NoUpdate() => null,
        final UpdateReady ready => NoticePill(
          text: _offer(ready),
          icon: LineIcons.download,
          isProblem: ready.failure != null,
          onTap: () => unawaited(controller.install()),
          onDismiss: controller.later,
        ),
        UpdateDownloading(:final release, :final progress) => NoticePill(
          text: 'Downloading ${release.version}, ${(progress * 100).floor()}%',
          icon: LineIcons.download,
          progress: progress,
        ),
      };

  static String _offer(UpdateReady ready) => switch (ready.failure) {
    _ when !ready.installsOver =>
      'Version ${ready.release.version} has a new signing key. Tap to download it, remove this '
          'app, then open the file.',
    null =>
      'Update to ${ready.release.version} (${(ready.release.bytes / 1000000).ceil()} MB)',
    UpdateFailureReason.download => 'Download stopped. Try again',
    UpdateFailureReason.damaged => 'File damaged. Try again',
    UpdateFailureReason.installer => 'Could not open it. Try again',
  };
}
