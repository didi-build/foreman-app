import 'package:flutter/widgets.dart';

/// Runs Didi's commands for a screen, and keeps a plain message when one does not go through.
mixin RunsCommands<T extends StatefulWidget> on State<T> {
  String? _commandError;

  String? get commandError => _commandError;

  /// Whether the command was taken.
  Future<bool> run(Future<void> command) async {
    if (_commandError != null) setState(() => _commandError = null);
    try {
      await command;
      return true;
    } on Exception catch (error) {
      debugPrint('A command failed: $error');
      if (mounted) {
        setState(() => _commandError = 'That did not go through. Try again.');
      }
      return false;
    }
  }
}
