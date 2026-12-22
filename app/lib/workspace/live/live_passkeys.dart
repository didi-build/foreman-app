import 'dart:convert';

import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:http/http.dart' as http;

/// Passkeys against Foreman's service. The service makes each challenge and checks each answer,
/// this device's passkeys sign it, and the app only carries both across.
class LivePasskeys implements Passkeys {
  LivePasskeys({
    required this._http,
    required this._service,
    required this._signInWay,
    required this._device,
    required this._onSignedIn,
  });

  static const _giveUpAfter = Duration(seconds: 15);

  final http.Client _http;
  final Uri _service;
  final SignInWay _signInWay;
  final PasskeyDevice _device;
  final void Function() _onSignedIn;

  @override
  Future<void> signIn() async {
    final options = await _post('sign-in/passkey/options');
    final signed = await _device.use(options.body);
    if (signed == null) return;
    final answer = await _post('sign-in/passkey', {
      'answer': jsonDecode(signed),
    });
    final token = answer.statusCode == 204
        ? null
        : (jsonDecode(answer.body) as Map)['token'] as String;
    await _signInWay.accept(token);
    _onSignedIn();
  }

  @override
  Future<List<Passkey>> list() async {
    final answer = await _http
        .get(_service.resolve('passkeys'), headers: _signInWay.headers)
        .timeout(_giveUpAfter);
    _check(answer);
    final sent = jsonDecode(utf8.decode(answer.bodyBytes)) as Map;
    return [
      for (final passkey in sent['passkeys'] as List)
        Passkey(
          id: (passkey as Map)['id'] as String,
          name: passkey['name'] as String,
          createdAt: DateTime.parse(passkey['createdAt'] as String),
          lastUsedAt: switch (passkey['lastUsedAt']) {
            final String at => DateTime.parse(at),
            _ => null,
          },
        ),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<bool> add() async {
    final options = await _post('passkeys/options');
    final made = await _device.create(options.body);
    if (made == null) return false;
    await _post('passkeys', {
      'answer': jsonDecode(made),
      'name': await _device.name,
    });
    return true;
  }

  @override
  Future<void> remove(String id) => _post('passkeys/remove', {'id': id});

  Future<http.Response> _post(String path, [Object body = const {}]) async {
    final answer = await _http
        .post(
          _service.resolve(path),
          headers: {..._signInWay.headers, 'content-type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(_giveUpAfter);
    _check(answer);
    return answer;
  }

  static void _check(http.Response answer) {
    if (answer.statusCode == 403) {
      throw const Problem(
        'A passkey can be added in the first ten minutes after signing in with Google. '
        'Sign out, sign in with Google, and come back here.',
      );
    }
    if (answer.statusCode >= 300) {
      throw Exception('Passkeys answered ${answer.statusCode}');
    }
  }
}
