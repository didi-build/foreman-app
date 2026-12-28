import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/settings_group.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:material_ui/material_ui.dart';

/// The devices that sign in with a passkey. Removing one signs it out, for a phone that is lost.
class PasskeysScreen extends StatefulWidget {
  const PasskeysScreen(this.passkeys, {super.key});

  final Passkeys passkeys;

  @override
  State<PasskeysScreen> createState() => _PasskeysScreenState();
}

class _PasskeysScreenState extends State<PasskeysScreen> with RunsCommands {
  /// Null until the first answer.
  List<Passkey>? _known;

  @override
  void initState() {
    super.initState();
    run(_load());
  }

  Future<void> _load() async {
    final known = await widget.passkeys.list();
    if (mounted) setState(() => _known = known);
  }

  Future<void> _add() async {
    if (await widget.passkeys.add()) await _load();
  }

  Future<void> _remove(Passkey passkey) async {
    await widget.passkeys.remove(passkey.id);
    await _load();
  }

  Future<void> _askToRemove(Passkey passkey) async {
    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${passkey.name}?'),
        content: const Text('It is signed out, and its passkey stops working.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (isSure ?? false) await run(_remove(passkey));
  }

  @override
  Widget build(BuildContext context) {
    final known = _known;
    return PageFrame.within(
      title: 'Passkeys',
      otherwise: Paths.settings,
      error: commandError,
      body: ListView(
        padding: pagePadding,
        children: [
          const QuietNote(
            'A passkey signs you in with your fingerprint, face or screen lock.',
          ),
          const SizedBox(height: Space.s4),
          if (known != null && known.isNotEmpty) ...[
            SettingsGroup(
              title: 'Your devices',
              rows: [
                for (final passkey in known)
                  LinkRow(
                    passkey.name,
                    hint: _whenUsed(passkey),
                    onOpen: () => _askToRemove(passkey),
                  ),
              ],
            ),
            const SizedBox(height: Space.s4),
          ],
          if (known != null)
            FilledButton(
              onPressed: () => run(_add()),
              child: const Text('Add this device'),
            ),
        ],
      ),
    );
  }

  static String _whenUsed(Passkey passkey) => switch (passkey.lastUsedAt) {
    null => 'Added ${_date(passkey.createdAt)}, not used yet',
    final at => 'Last used ${_date(at)}',
  };

  static String _date(DateTime at) {
    final DateTime(:year, :month, :day) = at.toLocal();
    String two(int number) => '$number'.padLeft(2, '0');
    return '$year-${two(month)}-${two(day)}';
  }
}
