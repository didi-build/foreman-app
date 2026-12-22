// Seam: passkeys in the whole app (widget), with stand-ins for Foreman's service at the HTTP client
// and for the device's own passkeys.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/platform/passkeys/android_passkeys.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:http/http.dart' as http;

import '../support/fake_service.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

/// Signs whatever it is given, or does what the test says instead.
class _Device implements PasskeyDevice {
  Future<String?> Function(String options) answer = (options) async =>
      jsonEncode({'signed': jsonDecode(options)});

  @override
  Future<String> get name async => 'Pixel 9';

  @override
  Future<String?> create(String options) => answer(options);

  @override
  Future<String?> use(String options) => answer(options);
}

const _api = '/api/app/';

void main() {
  late FakeService service;
  late HandSignIn way;
  late _Device device;
  late List<Map<String, Object?>> passkeys;
  late bool isFresh;

  http.Response json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);

  setUp(() {
    way = HandSignIn();
    device = _Device();
    isFresh = true;
    passkeys = [
      {
        'id': 'old',
        'name': 'Old phone',
        'createdAt': '2026-12-01T12:00:00.000Z',
        'lastUsedAt': '2026-12-20T12:00:00.000Z',
      },
    ];
    service = FakeService();
    service.answer = (request) async {
      final body = request.method == 'POST' && request.body.isNotEmpty
          ? jsonDecode(request.body) as Map<String, dynamic>
          : const <String, dynamic>{};
      switch (request.url.path.replaceFirst(_api, '')) {
        case 'sign-in/passkey/options':
          return json({'challenge': 'c1'});
        case 'sign-in/passkey':
          return json({'token': 't'});
        case 'passkeys/options':
          return isFresh ? json({'challenge': 'c2'}) : json({}, 403);
        case 'passkeys/remove':
          passkeys.removeWhere((passkey) => passkey['id'] == body['id']);
          return http.Response('', 204);
        case 'passkeys' when request.method == 'POST':
          passkeys.add({
            'id': 'new',
            'name': body['name'],
            'createdAt': '2026-12-22T12:00:00.000Z',
            'lastUsedAt': null,
          });
          return json({'id': 'new'}, 201);
        case 'passkeys':
          return json({'passkeys': passkeys});
        default:
          return service.holdsUntilChanged(request);
      }
    };
  });

  Future<void> open(
    WidgetTester tester, {
    String? at,
    Brightness brightness = Brightness.light,
    PasskeyDevice? on,
  }) async {
    final live = service.connect(way, passkeyDevice: on ?? device);
    await openApp(
      tester,
      at: at,
      client: live,
      account: live,
      brightness: brightness,
    );
  }

  Map<String, dynamic> sentTo(String path) => jsonDecode(
    service.requests.lastWhere((it) => it.url.path == '$_api$path').body,
  ) as Map<String, dynamic>;

  testWidgets('signs in with a passkey', (tester) async {
    way.isSignedIn = false;
    await open(tester);
    await tap(tester, 'Use a passkey');
    expect(sentTo('sign-in/passkey'), {
      'answer': {
        'signed': {'challenge': 'c1'},
      },
    });
    expect(control('Main chat'), findsOneWidget);
  });

  testWidgets('says nothing when Didi backs out, and says why when there is no '
      'passkey', (tester) async {
    way.isSignedIn = false;
    await open(tester);
    device.answer = (_) async => null;
    await tap(tester, 'Use a passkey');
    expect(find.text('Sign in to see your projects.'), findsOneWidget);
    expect(find.textContaining('did not go through'), findsNothing);
    device.answer = (_) async => throw noPasskeyHere;
    await tap(tester, 'Use a passkey');
    expect(find.textContaining('no passkey on this phone yet'), findsOneWidget);
  });

  testWidgets('adds this device, and removes a lost one after asking', (
    tester,
  ) async {
    await open(tester, at: '/settings');
    await tester.scrollUntilVisible(find.text('Passkeys'), 200);
    await tester.pumpAndSettle();
    await tap(tester, RegExp('^Passkeys'));
    expect(find.text('Old phone'), findsOneWidget);

    await tap(tester, 'Add this device');
    expect(find.text('Pixel 9'), findsOneWidget);
    expect(find.text('Added 2026-12-22, not used yet'), findsOneWidget);

    await tap(tester, RegExp('^Old phone'));
    await tap(tester, 'Keep it');
    expect(find.text('Old phone'), findsOneWidget);
    await tap(tester, RegExp('^Old phone'));
    await tap(tester, 'Remove');
    expect(find.text('Old phone'), findsNothing);
    expect(find.text('Pixel 9'), findsOneWidget);
  });

  testWidgets('says to sign in again when that was too long ago', (
    tester,
  ) async {
    isFresh = false;
    await open(tester, at: '/settings/passkeys');
    await tap(tester, 'Add this device');
    expect(find.textContaining('first ten minutes'), findsOneWidget);
  });

  testWidgets('the phone says there is none in its own way', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      AndroidPasskeys.channel,
      (call) async => throw PlatformException(code: 'none'),
    );
    await expectLater(
      const AndroidPasskeys().use('{}'),
      throwsA(isA<Problem>()),
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('looks right in ${brightness.name}', (tester) async {
      await open(tester, at: '/settings/passkeys', brightness: brightness);
      await expectScreen(tester, 'passkeys-${brightness.name}');
      way.isSignedIn = false;
      await open(tester, brightness: brightness);
      await expectScreen(tester, 'sign-in-passkey-${brightness.name}');
    });
  }
}
