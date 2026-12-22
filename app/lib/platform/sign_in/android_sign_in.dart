import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:foreman_app/platform/sign_in/secret_storage.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:http/http.dart' as http;

/// Signs in through the phone's browser, because Google refuses to inside an app (Foreman's D-589).
///
/// The app makes a secret and sends only its hash along. The browser comes back with a code, and
/// the code together with the secret buys the token. Another app that catches the code has no use
/// for it.
class AndroidSignIn implements SignInWay {
  AndroidSignIn._(
    this._http,
    this._service,
    this._secrets,
    this._openPage,
    this._token,
    this._verifier,
  );

  /// With the session this phone already had, if any.
  static Future<AndroidSignIn> load({
    required http.Client http,
    required Uri service,
    required SecretStorage secrets,
    required Future<void> Function(Uri page) openPage,
  }) async => AndroidSignIn._(
    http,
    service,
    secrets,
    openPage,
    await secrets.read(_tokenKey),
    await secrets.read(_verifierKey),
  );

  static const _tokenKey = 'session';

  /// Kept outside the app's memory too: Android may close the app while Didi is in the browser.
  static const _verifierKey = 'sign-in';
  static const _giveUpAfter = Duration(seconds: 15);

  final http.Client _http;
  final Uri _service;
  final SecretStorage _secrets;
  final Future<void> Function(Uri page) _openPage;
  String? _token;
  String? _verifier;

  @override
  bool get mayBeSignedIn => _token != null;

  @override
  Map<String, String> get headers => {
    if (_token case final token?) 'authorization': 'Bearer $token',
  };

  @override
  Future<void> start() async {
    final random = Random.secure();
    final verifier = _base64([
      for (var index = 0; index < 32; index++) random.nextInt(256),
    ]);
    final challenge = _base64(sha256.convert(ascii.encode(verifier)).bytes);
    _verifier = verifier;
    await _secrets.write(_verifierKey, verifier);
    await _openPage(
      _service
          .resolve('sign-in/android')
          .replace(queryParameters: {'challenge': challenge}),
    );
  }

  @override
  Future<bool> finish(String? code) async {
    // A link can come from anywhere. Only the first after Didi's own tap counts.
    final verifier = _verifier;
    if (verifier == null) return false;
    _verifier = null;
    await _secrets.write(_verifierKey, null);
    if (code == null) return false;
    final answer = await _http
        .post(
          _service.resolve('sign-in/android/session'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode({'code': code, 'verifier': verifier}),
        )
        .timeout(_giveUpAfter);
    if (answer.statusCode != 200) {
      throw Exception('The sign-in answered ${answer.statusCode}');
    }
    final token = (jsonDecode(answer.body) as Map)['token'] as String;
    await accept(token);
    return true;
  }

  @override
  Future<void> accept(String? token) async {
    await _secrets.write(_tokenKey, token);
    _token = token;
  }

  @override
  Future<void> forget() => accept(null);

  static String _base64(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');
}
