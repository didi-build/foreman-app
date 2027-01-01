import 'dart:async';
import 'dart:convert';

import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:foreman_app/workspace/live/chat_history.dart';
import 'package:foreman_app/workspace/live/live_passkeys.dart';
import 'package:foreman_app/workspace/live/live_team_guide.dart';
import 'package:foreman_app/workspace/live/live_workspace.dart';
import 'package:foreman_app/workspace/live/message_id.dart';
import 'package:foreman_app/workspace/team_guide.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:http/http.dart' as http;

typedef _Follower = ({
  void Function(Workspace) onUpdate,
  void Function(Trouble?)? onTrouble,
});

/// The client for Foreman's service (Foreman's ADR 0126 and 0128).
///
/// While someone follows, one question is always open: the service holds it until something
/// changes, and the app asks the next one at once. Didi can talk here, start a build,
/// change the settings, and sign in and out.
class LiveClient implements ForemanClient, Account {
  LiveClient({
    required this._http,
    required this._service,
    required this._signInWay,
    PasskeyDevice? passkeyDevice,
  }) {
    passkeys = passkeyDevice == null
        ? null
        : LivePasskeys(
            http: _http,
            service: _service,
            signInWay: _signInWay,
            device: passkeyDevice,
            onSignedIn: _startVisit,
          );
  }

  /// The pause after no answer, or after one that came back at once with nothing new.
  static const pause = Duration(seconds: 5);

  /// The pause after a change, so a burst of them is not a burst of questions.
  static const breath = Duration(milliseconds: 300);

  static const _giveUpAfter = Duration(seconds: 15);

  /// The service holds a question for up to 25 seconds.
  static const _giveUpHeldAfter = Duration(seconds: 40);

  final http.Client _http;

  /// The service's address, with a slash at its end.
  final Uri _service;
  final SignInWay _signInWay;

  @override
  late final Passkeys? passkeys;

  final _followers = <_Follower>{};
  final _history = ChatHistory();
  Workspace? _sent;
  String? _tag;
  Trouble? _trouble;

  /// The ids of messages that may or may not have reached Foreman, by where and what they say.
  /// Sending one again uses its id again.
  final _unsure = <(String, String), String>{};

  /// Ends the questions of before: each start and stop makes a new one.
  Completer<void> _round = Completer();
  Timer? _alarm;

  @override
  void Function() follow(
    void Function(Workspace) onUpdate, {
    void Function(Trouble?)? onTrouble,
  }) {
    final follower = (onUpdate: onUpdate, onTrouble: onTrouble);
    _followers.add(follower);
    if (_sent case final sent?) onUpdate(_history.addTo(sent));
    if (_trouble case final trouble?) onTrouble?.call(trouble);
    if (_followers.length == 1) _start();
    return () {
      _followers.remove(follower);
      if (_followers.isEmpty) _stop();
    };
  }

  void _stop() {
    _alarm?.cancel();
    _round.complete();
    _round = Completer();
  }

  void _start() {
    _stop();
    if (_followers.isEmpty) return;
    if (_signInWay.mayBeSignedIn) {
      unawaited(_keepAsking(_round));
    } else {
      _setTrouble(Trouble.signedOut);
    }
  }

  Future<void> _keepAsking(Completer<void> round) async {
    // The first question is answered at once, so a dead connection shows at once.
    var isFirst = true;
    while (!round.isCompleted) {
      final canWait = !isFirst && _tag != null && _trouble == null;
      isFirst = false;
      final rest = await _askOnce(round, canWait: canWait);
      if (round.isCompleted) return;
      if (rest > Duration.zero) await _rest(rest, round);
    }
  }

  Future<void> _rest(Duration time, Completer<void> round) {
    final rested = Completer<void>();
    _alarm = Timer(time, rested.complete);
    return Future.any([rested.future, round.future]);
  }

  /// How long to rest before the next question.
  Future<Duration> _askOnce(
    Completer<void> round, {
    required bool canWait,
  }) async {
    final taken = Stopwatch()..start();
    try {
      final answer = await _get(
        canWait ? 'workspace?wait=1' : 'workspace',
        round: round,
        giveUpAfter: canWait ? _giveUpHeldAfter : _giveUpAfter,
        headers: {'if-none-match': ?_tag},
      );
      if (round.isCompleted) return Duration.zero;
      switch (answer.statusCode) {
        case 200:
          final sent = readServiceAnswer(_json(answer));
          _sent = sent;
          _tag = answer.headers['etag'];
          _history.take(sent);
          _show();
          _setTrouble(null);
          return breath;
        case 304:
          _setTrouble(null);
          if (!canWait) return Duration.zero;
          final wasHeld = taken.elapsed > const Duration(seconds: 1);
          return wasHeld ? breath : pause;
        case 401:
          await _signInWay.forget();
          if (!round.isCompleted) _endVisit(Trouble.signedOut);
        default:
          _setTrouble(Trouble.unreachable);
      }
    } on Object {
      // No signal, no answer in time, or an answer that is not what the app expects.
      if (!round.isCompleted) _setTrouble(Trouble.unreachable);
    }
    return pause;
  }

  Future<http.Response> _get(
    String path, {
    required Duration giveUpAfter,
    Completer<void>? round,
    Map<String, String> headers = const {},
  }) async {
    final request = http.AbortableRequest(
      'GET',
      _service.resolve(path),
      abortTrigger: round?.future,
    )..headers.addAll({..._signInWay.headers, ...headers});
    return _http
        .send(request)
        .then(http.Response.fromStream)
        .timeout(giveUpAfter);
  }

  Map<String, dynamic> _json(http.Response answer) =>
      jsonDecode(utf8.decode(answer.bodyBytes)) as Map<String, dynamic>;

  void _show() {
    final sent = _sent;
    if (sent == null) return;
    final workspace = _history.addTo(sent);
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

  void _startVisit() {
    _endVisit(null);
    _start();
  }

  /// Forgets everything the last session showed.
  void _endVisit(Trouble? trouble) {
    _stop();
    _sent = null;
    _tag = null;
    _history.forget();
    _unsure.clear();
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
    _startVisit();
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

  // Talking

  @override
  Future<void> sendMessage(String conversationId, String text) async {
    final what = (conversationId, text);
    final id = _unsure.putIfAbsent(what, newMessageId);
    _history.startSending(conversationId, id, text);
    _show();
    try {
      await _post('messages', {
        'chatId': conversationId,
        'id': id,
        'text': text,
      });
      _unsure.remove(what);
    } on Object {
      _history.stopSending(id);
      _show();
      rethrow;
    }
  }

  @override
  Future<void> tryAgain(String conversationId) => _post('messages/try-again', {
    'chatId': conversationId,
    'id': newMessageId(),
  });

  Future<void> _post(
    String path,
    Map<String, Object> body, {
    Problem outdated = _planChanged,
  }) async {
    final answer = await _http
        .post(
          _service.resolve(path),
          headers: {..._signInWay.headers, 'content-type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(_giveUpAfter);
    if (answer.statusCode == 409) throw outdated;
    if (answer.statusCode != 204) {
      throw Exception('$path answered ${answer.statusCode}');
    }
  }

  @override
  Future<void> loadOlder(String conversationId) async {
    final round = _round;
    final before = _history.firstOf(conversationId);
    if (before == null) return;
    final path = Uri(
      path: 'messages',
      queryParameters: {'chatId': conversationId, 'before': before},
    );
    final answer = await _get('$path', giveUpAfter: _giveUpAfter);
    if (answer.statusCode != 200) {
      throw Exception('Older messages answered ${answer.statusCode}');
    }
    // A second tap may have brought them already, or Didi signed out.
    if (_history.firstOf(conversationId) != before || round != _round) return;
    _history.addOlder(conversationId, readOlderMessages(_json(answer)));
    _show();
  }

  // The team

  @override
  Future<TeamGuide> readTeamGuide() async {
    final answer = await _get('team-guide', giveUpAfter: _giveUpAfter);
    if (answer.statusCode != 200) {
      throw Exception('The team guide answered ${answer.statusCode}');
    }
    return readTeamGuideAnswer(_json(answer));
  }

  // Building

  @override
  Future<void> buildPlan(String workId, int planVersion) async {
    final work = _sent?.works.where((work) => work.id == workId).firstOrNull;
    final plan = work?.plan;
    if (plan == null || work?.planVersion != planVersion) throw _planChanged;
    await _post('works/build', {
      'workId': workId,
      'version': planVersion,
      'hash': plan.hash,
    });
  }

  @override
  Future<void> startAnyway(String workId) =>
      _post('works/start-anyway', {'workId': workId});

  static const _planChanged = Problem(
    'The plan has changed. Look at the new one first.',
  );

  @override
  Future<void> createProject(String messageId) => _post(
    'projects/create',
    {'messageId': messageId},
    outdated: const Problem(
      'This project has changed. Look at the newest card first.',
    ),
  );

  // Drawings

  @override
  Future<String> readDrawing(String conversationId, String messageId) async {
    final path = Uri(
      path: 'drawings',
      queryParameters: {'chatId': conversationId, 'messageId': messageId},
    );
    final answer = await _get('$path', giveUpAfter: _giveUpAfter);
    if (answer.statusCode != 200) {
      throw Exception('The drawing answered ${answer.statusCode}');
    }
    return _json(answer)['frame'] as String;
  }

  @override
  Future<void> pickDrawing(
    String conversationId,
    String messageId,
    List<int> choices,
  ) async {
    final what = (conversationId, '$messageId $choices');
    await _post(
      'drawings/pick',
      {
        'chatId': conversationId,
        'id': _unsure.putIfAbsent(what, newMessageId),
        'messageId': messageId,
        'choices': choices,
      },
      outdated: const Problem(
        'This drawing has changed. Look at the newest one first.',
      ),
    );
    _unsure.remove(what);
  }

  // Answering

  @override
  Future<void> answerRequest(String requestId, Answer answer) => _post(
    'requests/answer',
    {
      'requestId': requestId,
      'choice': answer.choice,
      'options': answer.options,
      'words': answer.words,
    },
    outdated: const Problem(
      'This request was answered or replaced in the meantime.',
    ),
  );

  // Closing and archiving

  static const _marks = {
    CloseMark.wontDo: 'wont_do',
    CloseMark.alreadyDone: 'already_done',
  };

  @override
  Future<void> closePlan(String workId, CloseMark mark, {String reason = ''}) =>
      _post('closures', {
        'workId': workId,
        'mark': _marks[mark]!,
        'reason': reason,
      });

  @override
  Future<void> reopenPlan(String workId) =>
      _post('closures', {'workId': workId, 'mark': 'reopened'});

  @override
  Future<void> archiveProject(String projectId, {required bool archived}) =>
      _post('closures', {
        'projectId': projectId,
        'mark': archived ? 'archived' : 'reopened',
      });

  // Settings

  @override
  Future<void> changeSettings(SettingsChange change) async {
    final values = <String, Object?>{
      'paused': change.paused,
      'stuckAfterMinutes': change.stuckAfterMinutes,
      'failedTries': change.failedTries,
      'dailySpendUsd': change.dailySpendUsd,
    };
    for (final MapEntry(key: name, :value) in values.entries) {
      if (value == null) continue;
      await _post('settings', {'name': name, 'value': value});
    }
  }

  @override
  Future<void> pauseProject(String projectId, {required bool paused}) => _post(
    'settings',
    {'name': 'paused', 'value': paused, 'projectId': projectId},
  );

  @override
  Future<void> useModel(TestedJob job, String model) => _post('models', {
    'job': testedJobs.entries.firstWhere((entry) => entry.value == job).key,
    'model': model,
  }, outdated: const Problem('This job cannot use that model any more.'));

  // Not yet, and no screen offers these on real work

  Future<void> _notYet() async =>
      throw const Problem('Foreman cannot take this yet');

  @override
  Future<void> pickDesign(String workId, String option) => _notYet();

  @override
  Future<void> forgetMemory(String projectId) => _notYet();
}
