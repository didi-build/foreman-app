// Seam: the Android sign-in (unit), with the service, the browser and the phone's key store
// replaced. The shapes are those of Foreman's app service (its D-589).
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/platform/sign_in/android_sign_in.dart';
import 'package:foreman_app/platform/sign_in/secret_storage.dart';
import 'package:http/http.dart' as http;

import '../support/fake_service.dart';

class _MemorySecrets implements SecretStorage {
  final kept = <String, String>{};

  @override
  Future<String?> read(String key) async => kept[key];

  @override
  Future<void> write(String key, String? value) async =>
      value == null ? kept.remove(key) : kept[key] = value;
}

void main() {
  late FakeService service;
  late _MemorySecrets secrets;
  late List<Uri> opened;

  setUp(() {
    service = FakeService()
      ..answer = (_) async => http.Response('{"token":"t-1"}', 200);
    secrets = _MemorySecrets();
    opened = [];
  });

  /// The app as it starts, with what the phone kept.
  Future<AndroidSignIn> start() => AndroidSignIn.load(
    http: service.client,
    service: Uri.parse('https://foreman.example/api/app/'),
    secrets: secrets,
    openPage: (page) async => opened.add(page),
  );

  test('opens the browser with the hash of a secret it keeps', () async {
    final signIn = await start();
    await signIn.start();
    final page = opened.single;
    expect(page.path, '/api/app/sign-in/android');
    final verifier = secrets.kept.values.single;
    expect(verifier, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
    final hash = sha256.convert(ascii.encode(verifier)).bytes;
    expect(page.queryParameters, {
      'challenge': base64Url.encode(hash).replaceAll('=', ''),
    });
    expect(page.toString(), isNot(contains(verifier)));
  });

  test('buys a token with the code and the secret, even after Android closed '
      'the app', () async {
    await (await start()).start();
    final verifier = secrets.kept.values.single;

    final reopened = await start();
    expect(reopened.mayBeSignedIn, isFalse);
    expect(await reopened.finish('code-1'), isTrue);
    final request = service.requests.single;
    expect(request.url.path, '/api/app/sign-in/android/session');
    expect(jsonDecode(request.body), {'code': 'code-1', 'verifier': verifier});
    expect(reopened.headers, {'authorization': 'Bearer t-1'});
    expect((await start()).headers, {'authorization': 'Bearer t-1'});
  });

  test('ignores a link nobody here asked for, and a second one', () async {
    final signIn = await start();
    expect(await signIn.finish('stolen'), isFalse);
    await signIn.start();
    await signIn.finish('code-1');
    expect(await signIn.finish('code-2'), isFalse);
    expect(service.requests, hasLength(1));
  });

  test('is not signed in when Didi backs out or the code is too old', () async {
    final signIn = await start();
    await signIn.start();
    expect(await signIn.finish(null), isFalse);
    expect(service.requests, isEmpty);

    service.answer = (_) async => http.Response('{"error":"expired"}', 400);
    await signIn.start();
    await expectLater(signIn.finish('old'), throwsException);
    expect(signIn.mayBeSignedIn, isFalse);
    expect(secrets.kept, isEmpty);
  });

  test('forgets a session that ended', () async {
    secrets.kept['session'] = 't-1';
    final signIn = await start();
    expect(signIn.mayBeSignedIn, isTrue);
    await signIn.forget();
    expect(signIn.headers, isEmpty);
    expect((await start()).mayBeSignedIn, isFalse);
  });
}
