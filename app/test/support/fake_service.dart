import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:foreman_app/workspace/live/account.dart';
import 'package:foreman_app/workspace/live/live_client.dart';
import 'package:http/http.dart' as http;

/// Foreman's own example answer: a copy of test/fixtures/app-workspace-example.json there.
final serviceExample = jsonDecode(
  File('test/fixtures/service-workspace.json').readAsStringSync(),
) as Map<String, dynamic>;

/// What Foreman's service sends about the team, from its real contracts of 2026-12-29.
final serviceTeamGuide = jsonDecode(
  File('test/fixtures/service-team-guide.json').readAsStringSync(),
) as Map<String, dynamic>;

/// Stands in for Foreman's service. It holds a question until [workspace] changes, as the real one
/// does. A test can replace what it answers.
class FakeService {
  late Future<http.Response> Function(http.Request) answer = holdsUntilChanged;
  final requests = <http.Request>[];

  Map<String, dynamic> _workspace = serviceExample;
  int _version = 1;

  /// Null for a Foreman that does not send it yet.
  Map<String, dynamic>? teamGuide = serviceTeamGuide;

  /// Made when a question is held, so it lives in the test's own time.
  Completer<void>? _changed;

  Map<String, dynamic> get workspace => _workspace;

  set workspace(Map<String, dynamic> next) {
    _workspace = next;
    _version++;
    _changed?.complete();
    _changed = null;
  }

  /// The questions about everything, and not the messages and other commands.
  Iterable<http.Request> get questions =>
      requests.where((request) => request.url.path.endsWith('/workspace'));

  Future<http.Response> holdsUntilChanged(http.Request request) async {
    if (request.method == 'POST') return http.Response('', 204);
    if (request.url.path.endsWith('/team-guide')) {
      final guide = teamGuide;
      return guide == null ? http.Response('{}', 404) : sends(guide);
    }
    final waits = request.url.queryParameters['wait'] == '1';
    if (waits && request.headers['if-none-match'] == '"$_version"') {
      await (_changed ??= Completer()).future;
    }
    return sends(_workspace, tag: '"$_version"');
  }

  late final http.Client client = _FakeHttp((request) {
    requests.add(request);
    return answer(request);
  });

  LiveClient connect(SignInWay way, {PasskeyDevice? passkeyDevice}) =>
      LiveClient(
        http: client,
        service: Uri.parse('https://foreman.example/api/app/'),
        signInWay: way,
        passkeyDevice: passkeyDevice,
      );

  static http.Response sends(
    Map<String, dynamic> workspace, {
    String tag = '"one"',
  }) => http.Response.bytes(
    utf8.encode(jsonEncode(workspace)),
    200,
    headers: {'etag': tag},
  );

  static http.Response refuses() => http.Response('{"error":"x"}', 401);
}

/// Answers from a function, and gives up a request when the app does.
class _FakeHttp extends http.BaseClient {
  _FakeHttp(this._answer);

  final Future<http.Response> Function(http.Request) _answer;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = await request.finalize().toBytes();
    final asked = http.Request(request.method, request.url)
      ..headers.addAll(request.headers)
      ..bodyBytes = body;
    final http.Response answer = await Future.any([
      _answer(asked),
      if (request case http.Abortable(:final abortTrigger?))
        abortTrigger.then((_) => throw http.RequestAbortedException()),
    ]);
    return http.StreamedResponse(
      Stream.value(answer.bodyBytes),
      answer.statusCode,
      headers: answer.headers,
    );
  }
}

/// A way to sign in that a test finishes by hand.
class HandSignIn implements SignInWay {
  HandSignIn({this.isSignedIn = true});

  bool isSignedIn;
  bool failsToFinish = false;
  int starts = 0;

  @override
  bool get mayBeSignedIn => isSignedIn;

  @override
  Map<String, String> get headers => const {'authorization': 'Bearer token'};

  @override
  Future<void> start() async => starts++;

  @override
  Future<bool> finish(String? code) async {
    if (code == null) return false;
    if (failsToFinish) throw Exception('expired');
    return isSignedIn = true;
  }

  @override
  Future<void> accept(String? token) async => isSignedIn = true;

  @override
  Future<void> forget() async => isSignedIn = false;
}
