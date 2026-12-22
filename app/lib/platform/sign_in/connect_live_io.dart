import 'package:foreman_app/platform/passkeys/android_passkeys.dart';
import 'package:foreman_app/platform/phone/open_page.dart';
import 'package:foreman_app/platform/sign_in/android_sign_in.dart';
import 'package:foreman_app/platform/sign_in/secret_storage.dart';
import 'package:foreman_app/workspace/live/live_client.dart';
import 'package:http/http.dart' as http;

/// Set only by a build that is signed with Didi's own key (.github/workflows/android.yml). Anyone
/// can sign an app with the temporary key, so an app with that one holds no session (ADR 0009).
const _usesRealData = bool.fromEnvironment('REAL_DATA');

/// The client for the real service, or null where the app shows sample data.
Future<LiveClient?> connectLive() async {
  if (!_usesRealData) return null;
  final client = http.Client();
  final service = Uri.https('foreman.didi.build', '/api/app/');
  return LiveClient(
    http: client,
    service: service,
    signInWay: await AndroidSignIn.load(
      http: client,
      service: service,
      secrets: const KeystoreStorage(),
      openPage: openPage,
    ),
    passkeyDevice: const AndroidPasskeys(),
  );
}
