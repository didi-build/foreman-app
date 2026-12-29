import 'package:flutter/services.dart';
import 'package:foreman_app/design/field_look.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/settings_group.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/workspace/archiver.dart';
import 'package:material_ui/material_ui.dart';

/// Where Didi gives this phone the key that archives repositories (ADR 0010).
class RepositoriesScreen extends StatefulWidget {
  const RepositoriesScreen(this.archiver, {required this.openPage, super.key});

  final Archiver archiver;
  final Future<void> Function(Uri page) openPage;

  @override
  State<RepositoriesScreen> createState() => _RepositoriesScreenState();
}

class _RepositoriesScreenState extends State<RepositoriesScreen>
    with RunsCommands {
  static final _gitHubApps = Uri.https(
    'github.com',
    '/organizations/didi-build/settings/apps',
  );

  final _appId = TextEditingController();

  /// Null until the phone answers.
  bool? _isReady;
  bool _isBusy = false;
  Setup? _setup;

  @override
  void initState() {
    super.initState();
    run(_look());
  }

  @override
  void dispose() {
    _appId.dispose();
    super.dispose();
  }

  Future<void> _look() async {
    final isReady = await widget.archiver.isReady;
    if (mounted) setState(() => _isReady = isReady);
  }

  Future<void> _setUp() async {
    setState(() => _isBusy = true);
    await run(() async {
      final setup = await widget.archiver.setUp(_appId.text);
      if (mounted) setState(() => _setup = setup);
      await _look();
    }());
    if (mounted) setState(() => _isBusy = false);
  }

  Future<void> _forget() async {
    await widget.archiver.forget();
    _setup = null;
    await _look();
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame.within(
      title: 'Repositories on GitHub',
      otherwise: Paths.settings,
      error: commandError,
      body: ListView(
        padding: pagePadding,
        children: [
          const QuietNote(
            'Archiving a project also archives its repository. Only this phone can do it, with '
            'your fingerprint each time.',
          ),
          const SizedBox(height: Space.s5),
          ...switch (_isReady) {
            null => const [],
            true => _ready(context),
            false => _steps(context),
          },
        ],
      ),
    );
  }

  List<Widget> _ready(BuildContext context) => [
    SettingsGroup(
      title: 'This phone',
      rows: [
        ActionRow(
          'Has the key',
          hint: 'It cannot be copied off this phone',
          action: 'Remove',
          onAction: () => run(_forget()),
        ),
      ],
    ),
    if (_setup == Setup.fileLeft) ...[
      const SizedBox(height: Space.s4),
      const Text(
        'One thing left: delete the key file from your downloads. The phone would not let '
        'Foreman do it.',
      ),
    ],
  ];

  List<Widget> _steps(BuildContext context) {
    final muted = context.text.bodySmall!.copyWith(
      color: context.colors.textMuted,
    );
    return [
      const Text(
        '1. On GitHub, open foreman-archiver. Its page shows the App ID, and "Generate a private '
        'key" downloads a file.',
      ),
      const SizedBox(height: Space.s3),
      OutlinedButton(
        onPressed: () => run(widget.openPage(_gitHubApps)),
        child: const Text('Open GitHub'),
      ),
      const SizedBox(height: Space.s5),
      const Text('2. Type the App ID.'),
      const SizedBox(height: Space.s3),
      Semantics(
        label: 'App ID',
        child: TextField(
          controller: _appId,
          onChanged: (_) => setState(() {}),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: context.text.bodyLarge,
          cursorColor: context.colors.text,
          decoration: fieldLook(context, hint: 'App ID', corner: 14),
        ),
      ),
      const SizedBox(height: Space.s5),
      const Text('3. Choose the file, and use your fingerprint.'),
      const SizedBox(height: Space.s3),
      FilledButton(
        onPressed: _appId.text.isEmpty || _isBusy ? null : _setUp,
        child: Text(_isBusy ? 'Checking' : 'Choose the key file'),
      ),
      const SizedBox(height: Space.s3),
      Text(
        'The key goes into the phone\'s own key store, and the file is deleted. Foreman\'s '
        'servers never see it.',
        style: muted,
      ),
    ];
  }
}
