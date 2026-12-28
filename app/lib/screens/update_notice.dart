import 'dart:async';

import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/notice_pill.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:foreman_app/platform/updates/update_controller.dart';
import 'package:material_ui/material_ui.dart';

/// A slim pill above the page when a newer version is ready. One tap downloads and installs it.
class UpdateNotice extends StatefulWidget {
  const UpdateNotice(this.controller, {super.key});

  final UpdateController controller;

  @override
  State<UpdateNotice> createState() => _UpdateNoticeState();
}

class _UpdateNoticeState extends State<UpdateNotice> {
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
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => AnimatedSize(
        duration: Motion.quick,
        curve: Motion.ease,
        alignment: Alignment.topCenter,
        child: switch (widget.controller.state) {
          NoUpdate() => const SizedBox(width: double.infinity),
          final UpdateReady ready => _strip(
            NoticePill(
              text: _offer(ready),
              icon: LineIcons.download,
              isProblem: ready.failure != null,
              onTap: () => unawaited(widget.controller.install()),
              onDismiss: widget.controller.later,
            ),
          ),
          UpdateDownloading(:final release, :final progress) => _strip(
            NoticePill(
              text:
                  'Downloading ${release.version}, ${(progress * 100).floor()}%',
              icon: LineIcons.download,
              progress: progress,
            ),
          ),
        },
      ),
    );
  }

  /// The pill has its own strip above the page, so it never covers the header or the chat.
  static Widget _strip(Widget pill) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(Space.s3, Space.s2, Space.s3, Space.s1),
    alignment: Alignment.center,
    child: pill,
  );

  static String _offer(UpdateReady ready) => switch (ready.failure) {
    _ when !ready.installsOver =>
      'Version ${ready.release.version} has a new signing key. Tap to download it, remove this '
          'app, then open the file.',
    null =>
      'Update to ${ready.release.version} (${(ready.release.bytes / 1000000).ceil()} MB)',
    UpdateFailureReason.download => 'The download stopped. Try again',
    UpdateFailureReason.damaged => 'The download was damaged. Try again',
    UpdateFailureReason.installer => 'Android did not open it. Try again',
  };
}
