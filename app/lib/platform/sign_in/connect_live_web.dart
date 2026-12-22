import 'package:foreman_app/platform/passkeys/browser_passkeys.dart';
import 'package:foreman_app/platform/sign_in/browser_sign_in.dart';
import 'package:foreman_app/workspace/live/live_client.dart';
import 'package:http/http.dart' as http;

/// The client for the real service on the app's real address, or null anywhere else, where the
/// app shows sample data (Foreman's D-584).
Future<LiveClient?> connectLive() async {
  if (Uri.base.host != 'foreman.didi.build') return null;
  final service = Uri.base.resolve('/api/app/');
  return LiveClient(
    http: http.Client(),
    service: service,
    signInWay: BrowserSignIn(service),
    passkeyDevice: BrowserPasskeys.ifSupported(),
  );
}
