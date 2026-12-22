import 'dart:async';
import 'dart:convert';

import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:foreman_app/workspace/live/live_workspace.dart';
import 'package:foreman_app/workspace/standing_answers.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:http/http.dart' as http;

typedef _Follower = ({
  void Function(Workspace) onUpdate,
  void Function(Trouble?)? onTrouble,
});

/// The client for Foreman's service (Foreman's ADR 0126).
///
/// It asks for everything every few seconds while someone follows. An unchanged answer is an empty
/// 304. Nothing can be changed through it yet except signing in and out.
class LiveClient implements ForemanClient, Account {
  LiveClient({
    required this._http,
    required this._service,
    required this._signInWay,
  });

  static const askEvery = Duration(seconds: 5);
  static const _giveUpAfter = Duration(seconds: 15);

  final http.Client _http;

  /// The service's address, with a slash at its end.
  final Uri _service;
  final SignInWay _signInWay;

  final _followers = <_Follower>{};
  Workspace? _sent;
  String? _tag;
  Trouble? _trouble;
  List<Asked> _asked = const [];
  Timer? _next;
  bool _asking = false;

  /// Goes up with each sign-in and sign-out, so an answer that was on its way is not shown after.
  int _visit = 0;

  @override
  void Function() follow(
    void Function(Workspace) onUpdate, {
    void Function(Trouble?)? onTrouble,
  }) {
    final follower = (onUpdate: onUpdate, onTrouble: onTrouble);
    _followers.add(follower);
    if (_sent case final sent?) onUpdate(withConversations(sent, _asked));
    if (_trouble case final trouble?) onTrouble?.call(trouble);
    unawaited(_ask());
    return () {
      _followers.remove(follower);
      if (_followers.isEmpty) _next?.cancel();
    };
  }

  /// Asks now, and then again and again while someone follows.
  Future<void> _ask() async {
    _next?.cancel();
    if (_asking || _followers.isEmpty) return;
    if (!_signInWay.mayBeSignedIn) return _endVisit(Trouble.signedOut);
    _asking = true;
    final visit = _visit;
    try {
      await _askOnce();
    } finally {
      _asking = false;
    }
    if (_followers.isEmpty) return;
    if (visit != _visit) return _ask();
    // Once signed out, only signing in helps.
    if (_isSignedOut) return;
    _next = Timer(askEvery, () => unawaited(_ask()));
  }

  bool get _isSignedOut =>
      _trouble == Trouble.signedOut || _trouble == Trouble.signInFailed;

  Future<void> _askOnce() async {
    final visit = _visit;
    try {
      final answer = await _http
          .get(
            _service.resolve('workspace'),
            headers: {..._signInWay.headers, 'if-none-match': ?_tag},
          )
          .timeout(_giveUpAfter);
      if (visit != _visit) return;
      switch (answer.statusCode) {
        case 200:
          _sent = readServiceAnswer(
            jsonDecode(utf8.decode(answer.bodyBytes)) as Map<String, dynamic>,
          );
          _tag = answer.headers['etag'];
          _show();
          _setTrouble(null);
        case 304:
          _setTrouble(null);
        case 401:
          await _signInWay.forget();
          _endVisit(Trouble.signedOut);
        default:
          _setTrouble(Trouble.unreachable);
      }
    } on Object {
      // No signal, no answer in time, or an answer that is not what the app expects.
      if (visit == _visit) _setTrouble(Trouble.unreachable);
    }
  }

  void _show() {
    final sent = _sent;
    if (sent == null) return;
    final workspace = withConversations(sent, _asked);
    for (final follower in _followers.toList()) {
      follower.onUpdate(workspace);
    }
  }

  void _setTrouble(Trouble? next) {
    if (next == _trouble) return;
    _trouble = next;
    for (final follower in _followers.toList()) {
      follower.onTrouble?.call(next);
    }
  }

  /// Forgets everything the last session showed.
  void _endVisit(Trouble? trouble) {
    _next?.cancel();
    _visit++;
    _sent = null;
    _tag = null;
    _asked = const [];
    _setTrouble(trouble);
  }

  // Signing in and out

  @override
  Future<void> signIn() => _signInWay.start();

  @override
  Future<void> finishSignIn(String? code) async {
    try {
      if (!await _signInWay.finish(code)) return;
    } on Object {
      return _endVisit(Trouble.signInFailed);
    }
    _endVisit(null);
    await _ask();
  }

  @override
  Future<void> signOut() async {
    final answer = await _http
        .post(_service.resolve('sign-out'), headers: _signInWay.headers)
        .timeout(_giveUpAfter);
    if (answer.statusCode != 204 && answer.statusCode != 401) {
      throw Exception('Signing out answered ${answer.statusCode}');
    }
    await _signInWay.forget();
    _endVisit(Trouble.signedOut);
  }

  // Commands

  @override
  Future<void> sendMessage(String conversationId, String text) async {
    final sent = _sent;
    final reply = sent == null ? null : standingReply(sent, text);
    if (reply == null) return _notYet();
    _asked = [..._asked, Asked(conversationId, text, reply)];
    _show();
  }

  Future<void> _notYet() async =>
      throw const Refused('Foreman cannot take this yet');

  @override
  Future<void> buildPlan(String workId, int planVersion) => _notYet();

  @override
  Future<void> pickDesign(String workId, String option) => _notYet();

  @override
  Future<void> changeSettings(SettingsChange change) => _notYet();

  @override
  Future<void> pauseProject(String projectId, {required bool paused}) =>
      _notYet();

  @override
  Future<void> forgetMemory(String projectId) => _notYet();
}
