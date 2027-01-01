import 'package:foreman_app/workspace/team_guide.dart';
import 'package:foreman_app/workspace/types.dart';

/// What to change; what is left out stays as it is.
class SettingsChange {
  const SettingsChange({
    this.paused,
    this.stuckAfterMinutes,
    this.failedTries,
    this.dailySpendUsd,
  });

  final bool? paused;
  final int? stuckAfterMinutes;
  final int? failedTries;
  final num? dailySpendUsd;
}

/// Why nothing new arrives.
enum Trouble {
  signedOut,

  /// Signed out, and the last try to sign in did not finish.
  signInFailed,
  unreachable,
}

/// Why a command was not taken, in words for Didi.
class Problem implements Exception {
  const Problem(this.message);

  final String message;

  @override
  String toString() => 'Problem: $message';
}

/// The one way the screens reach Foreman (Foreman's D-498).
///
/// Commands answer only whether they were taken, and throw when not. Every change, Didi's own
/// messages included, arrives through [follow], so the screens have one source for what they show.
abstract interface class ForemanClient {
  /// Calls [onUpdate] with everything as it is now and after each change, until the returned
  /// function is called. Calls [onTrouble] when that stops working, and with null once it works
  /// again.
  void Function() follow(
    void Function(Workspace) onUpdate, {
    void Function(Trouble?)? onTrouble,
  });

  /// Who is on the team and how it works. It changes only when Foreman does, so it is no part of
  /// [follow].
  Future<TeamGuide> readTeamGuide();

  Future<void> sendMessage(String conversationId, String text);

  /// Asks for an answer again after a [FailedMessage].
  Future<void> tryAgain(String conversationId);

  /// Brings the messages before the ones that are here.
  Future<void> loadOlder(String conversationId);

  /// Approves the plan Didi saw. Fails when the plan has changed since.
  Future<void> buildPlan(String workId, int planVersion);

  /// Starts a plan that Didi approved without waiting for the work it names.
  Future<void> startAnyway(String workId);

  /// Creates the project on the card of that message, or goes on with one that stopped. Fails when
  /// the card was replaced since.
  Future<void> createProject(String messageId);

  /// The picture of the drawing on that message: a page that a model wrote, so only for a closed
  /// frame.
  Future<String> readDrawing(String conversationId, String messageId);

  /// Sends what Didi chose on a drawing, as an index for each part. Fails when a newer drawing took
  /// its place.
  Future<void> pickDrawing(
    String conversationId,
    String messageId,
    List<int> choices,
  );

  /// Answers an open request. Fails when it was answered or replaced in the meantime.
  Future<void> answerRequest(String requestId, Answer answer);

  /// Stops a plan until it is opened again. Nothing of it is lost.
  Future<void> closePlan(String workId, CloseMark mark, {String reason = ''});

  Future<void> reopenPlan(String workId);

  /// Hides a project and stops its work, or brings it back.
  Future<void> archiveProject(String projectId, {required bool archived});

  Future<void> pickDesign(String workId, String option);

  Future<void> changeSettings(SettingsChange change);

  Future<void> pauseProject(String projectId, {required bool paused});

  /// Gives a job another model, from its next run on.
  Future<void> useModel(TestedJob job, String model);

  Future<void> forgetMemory(String projectId);
}
