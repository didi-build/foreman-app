// Seam: archiving a repository from the phone (unit), with GitHub at the HTTP client and the
// phone's key store replaced.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/platform/github/github_archiver.dart';
import 'package:foreman_app/platform/github/signing_key.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:foreman_app/workspace/archiver.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _Key implements SigningKey {
  bool here = false;
  bool backsOut = false;
  bool fileStays = false;
  final reasons = <String>[];
  final signed = <String>[];

  @override
  Future<bool> get isHere async => here;

  @override
  Future<bool> choose() async => here = true;

  @override
  Future<bool> removeFile() async => !fileStays;

  @override
  Future<Uint8List?> sign(Uint8List content, {required String reason}) async {
    reasons.add(reason);
    signed.add(utf8.decode(content));
    return backsOut ? null : Uint8List.fromList([251, 255, 1]);
  }

  @override
  Future<void> forget() async => here = false;
}

void main() {
  late _Key key;
  late List<String> calls;
  late Map<String, http.Response Function(http.Request)> gitHub;
  late GitHubArchiver archiver;

  http.Response json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);

  setUp(() {
    key = _Key();
    calls = [];
    gitHub = {
      'GET /orgs/didi-build/installation': (_) => json({
        'id': 7,
        'permissions': {'administration': 'write', 'metadata': 'read'},
      }),
      'POST /app/installations/7/access_tokens': (_) =>
          json({'token': 'short'}, 201),
      'PATCH /repos/didi-build/notes': (request) =>
          json({'archived': (jsonDecode(request.body) as Map)['archived']}),
      'DELETE /installation/token': (_) => http.Response('', 204),
      'GET /repos/didi-build/notes': (_) => json({'archived': false}),
    };
    archiver = GitHubArchiver(
      http: MockClient((request) async {
        expect(request.url.origin, 'https://api.github.com');
        final call = '${request.method} ${request.url.path}';
        final carries = request.headers['authorization'] ?? 'nothing';
        calls.add('$call with ${carries.split('.').first}');
        return gitHub[call]!(request);
      }),
      key: key,
      storage: MemoryStorage(),
      now: () => DateTime.utc(2026, 12, 29),
    );
  });

  test('setting up checks the key with GitHub before the file goes', () async {
    expect(await archiver.isReady, isFalse);
    expect(await archiver.setUp('42'), Setup.done);
    expect(await archiver.isReady, isTrue);

    final [header, claims] = key.signed.single.split('.');
    Object? read(String part) =>
        jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(part))));
    expect(read(header), {'alg': 'RS256', 'typ': 'JWT'});
    final now = DateTime.utc(2026, 12, 29).millisecondsSinceEpoch ~/ 1000;
    expect(read(claims), {'iat': now - 60, 'exp': now + 300, 'iss': '42'});
  });

  test('says when the key file could not be deleted', () async {
    key.fileStays = true;
    expect(await archiver.setUp('42'), Setup.fileLeft);
  });

  for (final (name, answer) in [
    ('a key of another App', () => json({}, 401)),
    ('an App that is not installed', () => json({}, 404)),
    (
      'an App that may not archive',
      () => json({'id': 7, 'permissions': <String, String>{}}),
    ),
  ]) {
    test('does not keep $name', () async {
      gitHub['GET /orgs/didi-build/installation'] = (_) => answer();
      await expectLater(archiver.setUp('42'), throwsA(isA<Problem>()));
      expect(await archiver.isReady, isFalse);
      expect(key.here, isFalse);
    });
  }

  test(
    'archives with a token for that one repository, and gives it back',
    () async {
      await archiver.setUp('42');
      calls.clear();
      late Object? asked;
      gitHub['POST /app/installations/7/access_tokens'] = (request) {
        asked = jsonDecode(request.body);
        return json({'token': 'short'}, 201);
      };
      expect(
        await archiver.setArchived('didi-build/notes', archived: true),
        isTrue,
      );
      expect(asked, {
        'repositories': ['notes'],
        'permissions': {'administration': 'write'},
      });
      expect(key.reasons.last, 'Archive didi-build/notes');
      final proof = 'Bearer ${key.signed.last.split('.').first}';
      expect(calls, [
        'GET /orgs/didi-build/installation with $proof',
        'POST /app/installations/7/access_tokens with $proof',
        'PATCH /repos/didi-build/notes with Bearer short',
        'DELETE /installation/token with Bearer short',
      ]);
    },
  );

  test('gives the token back when GitHub refuses the change', () async {
    await archiver.setUp('42');
    gitHub['PATCH /repos/didi-build/notes'] = (_) => json({}, 403);
    await expectLater(
      archiver.setArchived('didi-build/notes', archived: true),
      throwsException,
    );
    expect(calls.last, startsWith('DELETE /installation/token'));
  });

  test('asks GitHub nothing when Didi backs out', () async {
    await archiver.setUp('42');
    calls.clear();
    key.backsOut = true;
    expect(
      await archiver.setArchived('didi-build/notes', archived: false),
      isFalse,
    );
    expect(key.reasons.last, 'Restore didi-build/notes');
    expect(calls, isEmpty);
  });

  test("never touches Foreman's own repositories or another owner's", () async {
    await archiver.setUp('42');
    key.reasons.clear();
    for (final repository in [
      'didi-build/foreman',
      'didi-build/Launchpad',
      'didi-build/foreman-app',
      'didi-build/foreman-projects',
      'someone/notes',
      'didi-build/notes/../foreman',
      'didi-build/..',
      'notes',
    ]) {
      expect(mayArchive(repository), isFalse, reason: repository);
      await expectLater(
        archiver.setArchived(repository, archived: true),
        throwsA(isA<Problem>()),
      );
    }
    expect(key.reasons, isEmpty);
    expect(mayArchive('didi-build/form-trial'), isTrue);
  });

  test('looks without a key', () async {
    expect(await archiver.isArchived('didi-build/notes'), isFalse);
    expect(calls, ['GET /repos/didi-build/notes with nothing']);
  });
}
