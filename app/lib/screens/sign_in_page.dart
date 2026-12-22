import 'package:foreman_app/screens/error_line.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/screens/welcome_frame.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:material_ui/material_ui.dart';

/// Shown in place of everything until Didi signs in.
class SignInPage extends StatefulWidget {
  const SignInPage(this.account, {required this.hasFailed, super.key});

  final Account account;

  /// The last sign-in did not finish.
  final bool hasFailed;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> with RunsCommands {
  @override
  Widget build(BuildContext context) {
    return WelcomeFrame(
      title: 'Foreman',
      text: widget.hasFailed
          ? 'The sign-in did not finish. Try once more.'
          : 'Sign in to see your projects.',
      below: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => run(widget.account.signIn()),
            child: const Text('Sign in with Google'),
          ),
        ),
        if (widget.account.passkeys case final passkeys?)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => run(passkeys.signIn()),
              child: const Text('Use a passkey'),
            ),
          ),
        if (commandError case final error?) ErrorLine(error),
      ],
    );
  }
}
