import 'package:flutter/services.dart';
import 'package:foreman_app/platform/github/signing_key.dart';
import 'package:foreman_app/workspace/client.dart';

/// The key in Android's own key store (android/app/src/main/kotlin/GitHubKey.kt).
class AndroidSigningKey implements SigningKey {
  const AndroidSigningKey();

  static const channel = MethodChannel('build.didi.foreman/github-key');

  @override
  Future<bool> get isHere async => await _ask<bool>('isHere') ?? false;

  @override
  Future<bool> choose() async => await _ask<bool>('choose') ?? false;

  @override
  Future<bool> removeFile() async => await _ask<bool>('removeFile') ?? false;

  @override
  Future<Uint8List?> sign(Uint8List content, {required String reason}) =>
      _ask<Uint8List>('sign', {'content': content, 'reason': reason});

  @override
  Future<void> forget() => _ask<void>('forget');

  Future<T?> _ask<T>(String method, [Object? arguments]) async {
    try {
      return await channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      throw switch (error.code) {
        'no_key' => const Problem(
          'This phone has no key for GitHub any more. That happens when a fingerprint is added. '
          'Set it up again under Settings, Repositories on GitHub.',
        ),
        'not_a_key' => const Problem(
          'That file is not a private key from GitHub. Its name ends in .private-key.pem.',
        ),
        // Android's own words, such as that no fingerprint is set up.
        'fingerprint' => Problem(
          error.message ?? 'The fingerprint did not work.',
        ),
        'old_android' => const Problem('This needs Android 9 or later.'),
        _ => error,
      };
    }
  }
}
