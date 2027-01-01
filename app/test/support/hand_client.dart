import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/sample/sample_team_guide.dart';
import 'package:foreman_app/workspace/team_guide.dart';
import 'package:foreman_app/workspace/types.dart';

/// A client a test drives by hand: it says what the test tells it to, and takes or refuses every
/// command.
class HandClient implements ForemanClient {
  HandClient({this.workspace, this.refuses = false});

  Workspace? workspace;
  bool refuses;
  final commands = <String>[];

  late void Function(Workspace) _onUpdate;
  void Function(Trouble?)? _onTrouble;

  void say(Workspace next) => _onUpdate(workspace = next);

  void trouble(Trouble? trouble) => _onTrouble?.call(trouble);

  Future<void> _take(String command) async {
    commands.add(command);
    if (refuses) throw Exception('offline');
  }

  @override
  void Function() follow(
    void Function(Workspace) onUpdate, {
    void Function(Trouble?)? onTrouble,
  }) {
    _onUpdate = onUpdate;
    _onTrouble = onTrouble;
    if (workspace case final workspace?) onUpdate(workspace);
    return () {};
  }

  @override
  Future<TeamGuide> readTeamGuide() async {
    await _take('team guide');
    return sampleTeamGuide;
  }

  @override
  Future<void> sendMessage(String conversationId, String text) =>
      _take('send $conversationId: $text');

  @override
  Future<void> tryAgain(String conversationId) =>
      _take('try again $conversationId');

  @override
  Future<void> loadOlder(String conversationId) =>
      _take('older $conversationId');

  @override
  Future<void> buildPlan(String workId, int planVersion) =>
      _take('build $workId $planVersion');

  @override
  Future<void> createProject(String messageId) => _take('create $messageId');

  @override
  Future<String> readDrawing(String conversationId, String messageId) async {
    await _take('drawing $messageId');
    return '';
  }

  @override
  Future<void> pickDrawing(
    String conversationId,
    String messageId,
    List<int> choices,
  ) => _take('pick $messageId: $choices');

  @override
  Future<void> startAnyway(String workId) => _take('start anyway $workId');

  @override
  Future<void> answerRequest(String requestId, Answer answer) => _take(
    'answer $requestId: ${answer.choice} ${answer.options} ${answer.words}',
  );

  @override
  Future<void> closePlan(String workId, CloseMark mark, {String reason = ''}) =>
      _take('close $workId: ${mark.name} $reason');

  @override
  Future<void> reopenPlan(String workId) => _take('reopen $workId');

  @override
  Future<void> archiveProject(String projectId, {required bool archived}) =>
      _take('archive $projectId $archived');

  @override
  Future<void> pickDesign(String workId, String option) =>
      _take('pick $workId: $option');

  @override
  Future<void> changeSettings(SettingsChange change) => _take('settings');

  @override
  Future<void> pauseProject(String projectId, {required bool paused}) =>
      _take('pause $projectId $paused');

  @override
  Future<void> useModel(TestedJob job, String model) =>
      _take('use $model for ${job.name}');

  @override
  Future<void> forgetMemory(String projectId) => _take('forget $projectId');
}
