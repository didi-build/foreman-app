import 'package:flutter/services.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/live/account.dart';

/// Android's own passkeys (android/app/src/main/kotlin/Passkeys.kt).
class AndroidPasskeys implements PasskeyDevice {
  const AndroidPasskeys();

  static const channel = MethodChannel('build.didi.foreman/passkeys');

  @override
  Future<String> get name async =>
      await channel.invokeMethod<String>('name') ?? 'Android phone';

  @override
  Future<String?> create(String options) =>
      channel.invokeMethod<String>('create', options);

  @override
  Future<String?> use(String options) async {
    try {
      return await channel.invokeMethod<String>('use', options);
    } on PlatformException catch (error) {
      if (error.code == 'none') throw noPasskeyHere;
      rethrow;
    }
  }
}

const noPasskeyHere = Problem(
  'There is no passkey on this phone yet. Sign in with Google, then add one in Settings.',
);
