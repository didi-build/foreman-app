import 'package:foreman_app/workspace/live/account.dart';
import 'package:url_launcher/url_launcher.dart';

/// Signs in on this page. The browser keeps the session in a cookie the app cannot read, and
/// comes back to a new start of the app.
class BrowserSignIn implements SignInWay {
  const BrowserSignIn(this._service);

  final Uri _service;

  @override
  bool get mayBeSignedIn => true;

  @override
  Map<String, String> get headers => const {};

  @override
  Future<void> start() =>
      launchUrl(_service.resolve('sign-in/google'), webOnlyWindowName: '_self');

  @override
  Future<bool> finish(String? code) async => false;

  @override
  Future<void> accept(String? token) async {}

  @override
  Future<void> forget() async {}
}
