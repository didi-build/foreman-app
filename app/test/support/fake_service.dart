import 'dart:convert';
import 'dart:io';

import 'package:foreman_app/workspace/live/account.dart';
import 'package:foreman_app/workspace/live/live_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Foreman's own example answer: a copy of test/fixtures/app-workspace-example.json there.
final serviceExample = jsonDecode(
  File('test/fixtures/service-workspace.json').readAsStringSync(),
) as Map<String, dynamic>;

/// Stands in for Foreman's service. A test sets what it answers.
class FakeService {
  Future<http.Response> Function(http.Request) answer = (_) async =>
      sends(serviceExample);
  final requests = <http.Request>[];

  late final http.Client client = MockClient((request) {
    requests.add(request);
    return answer(request);
  });

  LiveClient connect(SignInWay way) => LiveClient(
    http: client,
    service: Uri.parse('https://foreman.example/api/app/'),
    signInWay: way,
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
  Future<void> forget() async => isSignedIn = false;
}
