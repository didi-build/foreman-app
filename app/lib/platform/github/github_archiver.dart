import 'dart:convert';

import 'package:foreman_app/platform/github/signing_key.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:foreman_app/workspace/archiver.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:http/http.dart' as http;

/// Talks to GitHub itself, so nothing that opens a repository passes through Foreman's service.
///
/// Each change signs one short proof with the phone's key, trades it for a token that reaches one
/// repository, makes the one change and gives the token back.
class GitHubArchiver implements Archiver {
  GitHubArchiver({
    required this._http,
    required this._key,
    required this._storage,
    this._now = DateTime.now,
  });

  static const _appIdName = 'github-archiver-app-id';
  static const _giveUpAfter = Duration(seconds: 15);
  static const _organization = 'didi-build';

  final http.Client _http;

  /// Null where there is no safe place for one.
  final SigningKey? _key;
  final PhoneStorage _storage;
  final DateTime Function() _now;

  @override
  bool get canHoldKey => _key != null;

  @override
  Future<bool> get isReady async =>
      _storage.read(_appIdName) != null && (await _key?.isHere ?? false);

  @override
  Future<Setup?> setUp(String appId) async {
    final key = _key!;
    if (!await key.choose()) return null;
    try {
      final proof = await _proof(appId, reason: 'Check the key with GitHub');
      if (proof == null) {
        await key.forget();
        return null;
      }
      final installation = await _installation(proof);
      final allowed = installation['permissions'] as Map;
      if (allowed['administration'] != 'write') {
        throw const Problem(
          'This GitHub App may not archive repositories. It needs the permission '
          'Administration, read and write.',
        );
      }
    } on Object {
      // The file is still there, so Didi can try again.
      await key.forget();
      rethrow;
    }
    await _storage.write(_appIdName, appId);
    return await key.removeFile() ? Setup.done : Setup.fileLeft;
  }

  @override
  Future<void> forget() async {
    await _key?.forget();
    await _storage.write(_appIdName, null);
  }

  @override
  Future<bool> isArchived(String repository) async {
    // Every project's repository is public (Foreman's D-348).
    final answer = await _send('GET', '/repos/$repository');
    return _read(answer, 200)['archived'] as bool;
  }

  @override
  Future<bool> setArchived(String repository, {required bool archived}) async {
    if (!mayArchive(repository)) {
      throw Problem('$repository is one that Foreman needs.');
    }
    final appId = _storage.read(_appIdName);
    if (appId == null) throw const Problem('This phone has no key for GitHub.');
    final proof = await _proof(
      appId,
      reason: '${archived ? 'Archive' : 'Restore'} $repository',
    );
    if (proof == null) return false;

    final installation = await _installation(proof);
    final granted = _read(
      await _send(
        'POST',
        '/app/installations/${installation['id']}/access_tokens',
        bearer: proof,
        body: {
          'repositories': [repository.split('/').last],
          'permissions': {'administration': 'write'},
        },
      ),
      201,
    );
    final token = granted['token'] as String;
    try {
      final changed = _read(
        await _send(
          'PATCH',
          '/repos/$repository',
          bearer: token,
          body: {'archived': archived},
        ),
        200,
      );
      if (changed['archived'] != archived) {
        throw Exception('GitHub left $repository as it was');
      }
    } finally {
      // It would end by itself within the hour.
      await _send(
        'DELETE',
        '/installation/token',
        bearer: token,
      ).then<void>((_) {}, onError: (Object _) {});
    }
    return true;
  }

  /// What a GitHub App shows to say who it is: signed by its key, and good for five minutes.
  Future<String?> _proof(String appId, {required String reason}) async {
    String part(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');
    String json(Object value) => part(utf8.encode(jsonEncode(value)));

    final now = _now().millisecondsSinceEpoch ~/ 1000;
    final content = [
      json({'alg': 'RS256', 'typ': 'JWT'}),
      // A minute back, for a phone whose clock is ahead, as GitHub advises.
      json({'iat': now - 60, 'exp': now + 5 * 60, 'iss': appId}),
    ].join('.');
    final signature = await _key!.sign(utf8.encode(content), reason: reason);
    return signature == null ? null : '$content.${part(signature)}';
  }

  Future<Map<String, dynamic>> _installation(String proof) async {
    final answer = await _send(
      'GET',
      '/orgs/$_organization/installation',
      bearer: proof,
    );
    return switch (answer.statusCode) {
      401 => throw const Problem(
        'GitHub did not accept this key. Check that the App ID and the key are of the same '
        'GitHub App.',
      ),
      404 => throw const Problem(
        'This GitHub App is not installed on $_organization yet.',
      ),
      _ => _read(answer, 200),
    };
  }

  Future<http.Response> _send(
    String method,
    String path, {
    String? bearer,
    Object? body,
  }) async {
    final request = http.Request(method, Uri.https('api.github.com', path))
      ..headers.addAll({
        'accept': 'application/vnd.github+json',
        'x-github-api-version': '2022-11-28',
        'authorization': ?(bearer == null ? null : 'Bearer $bearer'),
      });
    if (body != null) request.body = jsonEncode(body);
    return http.Response.fromStream(
      await _http.send(request).timeout(_giveUpAfter),
    );
  }

  static Map<String, dynamic> _read(http.Response answer, int expected) {
    if (answer.statusCode != expected) {
      throw Exception('GitHub answered ${answer.statusCode}');
    }
    return jsonDecode(utf8.decode(answer.bodyBytes)) as Map<String, dynamic>;
  }
}
