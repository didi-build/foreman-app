import 'dart:async';

import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:foreman_app/platform/updates/update_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Tells Didi above the page when a newer version is ready, and installs it.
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
      builder: (context, _) => switch (widget.controller.state) {
        NoUpdate() => const SizedBox.shrink(),
        final UpdateReady ready => _Notice(
          title: 'Version ${ready.release.version} is ready',
          detail: _detail(ready),
          isProblem: ready.failure != null,
          actions: [
            TextButton(
              onPressed: widget.controller.later,
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () => unawaited(widget.controller.install()),
              child: Text(switch (ready) {
                UpdateReady(installsOver: false) => 'Download it',
                UpdateReady(failure: null) => 'Update',
                _ => 'Try again',
              }),
            ),
          ],
        ),
        UpdateDownloading(:final release, :final progress) => _Notice(
          title: 'Downloading version ${release.version}',
          detail: '${(progress * 100).floor()}%',
          progress: progress,
        ),
      },
    );
  }

  static String _detail(UpdateReady ready) => switch (ready.failure) {
    _ when !ready.installsOver =>
      'This one has a new signing key. Download it, remove the app you have, then open the '
          'downloaded file.',
    null => '${(ready.release.bytes / 1000000).ceil()} MB to download',
    UpdateFailureReason.download =>
      'The download did not finish. Check your signal and try again.',
    UpdateFailureReason.damaged =>
      'The downloaded file was damaged, so it was removed.',
    UpdateFailureReason.installer =>
      'Android could not open its install screen.',
  };
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.title,
    required this.detail,
    this.isProblem = false,
    this.progress,
    this.actions = const [],
  });

  final String title;
  final String detail;
  final bool isProblem;
  final double? progress;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(Space.s3),
        padding: const EdgeInsets.all(Space.s4),
        decoration: BoxDecoration(
          color: colors.card,
          border: Border.all(color: colors.line),
          borderRadius: Corners.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleMedium),
            Text(
              detail,
              style: context.text.bodySmall!.copyWith(
                color: isProblem ? colors.problem : colors.textMuted,
              ),
            ),
            if (progress case final progress?) ...[
              const SizedBox(height: Space.s3),
              LinearProgressIndicator(
                value: progress,
                minHeight: Space.s2,
                borderRadius: Corners.small,
                color: colors.action,
                backgroundColor: colors.soft,
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: Space.s2),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Wrap(spacing: Space.s2, children: actions),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
