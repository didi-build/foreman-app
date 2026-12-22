import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/standing_answers.dart';
import 'package:foreman_app/workspace/types.dart';

// What Foreman's service sends (Foreman's ADR 0126, src/core/app-workspace.ts there) and how it
// becomes the app's own workspace. The conversations are made here: Foreman stores none yet, so
// each thread is its work's card, and the main chat says what needs Didi and answers the three
// questions that are always there.

/// A question asked since the app opened. It is not stored, so it goes when the app closes.
class Asked {
  const Asked(this.conversationId, this.text, this.reply);

  final String conversationId;
  final String text;
  final StandingReply reply;
}

typedef _Json = Map<String, dynamic>;

/// The service's answer without its conversations, which [withConversations] adds.
Workspace readServiceAnswer(Map<String, dynamic> sent) => Workspace(
  readOnly: true,
  today: sent['today'] as String,
  projects: _each(sent['projects'], _project),
  works: _each(
    sent['works'],
    (work) => _work(work, answerPage: sent['answerPage'] as String),
  ),
  conversations: const {},
  settings: _settings(sent['settings'] as _Json),
  pausedProjectIds: const {},
  costs: _each(sent['costs'], _cost),
  reports: _each(sent['reports'], _report),
  log: _each(sent['log'], _event),
);

/// A service that is older than the app may leave a list out.
List<T> _each<T>(Object? list, T Function(_Json) read) => [
  for (final item in list as List<dynamic>? ?? const []) read(item as _Json),
];

/// A service that is newer than the app may send a name the app does not know.
T _named<T extends Enum>(
  List<T> values,
  Object? name, {
  required T otherwise,
}) => values.asNameMap()[name] ?? otherwise;

Persona _persona(Object? name) =>
    _named(Persona.values, name, otherwise: Persona.foreman);

Project _project(_Json project) => Project(
  id: project['id'] as String,
  name: project['name'] as String,
  hosting: project['hosting'] as String,
  hasFileStorage: project['hasFileStorage'] as bool,
  packageRegistries: (project['packageRegistries'] as List).cast(),
);

Work _work(_Json work, {required String answerPage}) {
  final team = [for (final name in work['team'] as List) _persona(name)];
  final requests = _each(
    work['needs'],
    (request) => Request(
      id: request['id'] as String,
      persona: _persona(request['persona']),
      text: request['text'] as String,
    ),
  );
  return Work(
    id: work['id'] as String,
    projectId: work['projectId'] as String,
    title: work['title'] as String,
    stage: _named(
      WorkStage.values,
      work['stage'],
      otherwise: WorkStage.planning,
    ),
    working: work['working'] as bool,
    planVersion: 0,
    team: team.isEmpty ? const [Persona.foreman] : team,
    settled: const [],
    steps: _each(work['steps'], _step),
    need: requests.isEmpty
        ? null
        : OpenRequests(requests, answerPage: answerPage),
  );
}

Step _step(_Json step) => Step(
  title: step['title'] as String,
  persona: _persona(step['persona']),
  tasks: _each(
    step['tasks'],
    (task) => Task(
      task['text'] as String,
      _named(TaskState.values, task['state'], otherwise: TaskState.todo),
      note: task['note'] as String?,
    ),
  ),
);

OverallSettings _settings(_Json settings) => OverallSettings(
  paused: settings['paused'] as bool,
  stuckAfterMinutes: settings['stuckAfterMinutes'] as int?,
  failedTries: settings['failedTries'] as int?,
  dailySpendUsd: settings['dailySpendUsd'] as num?,
  docsSites: settings['docsSites'] as int,
);

CostEntry _cost(_Json entry) => CostEntry(
  day: entry['day'] as String,
  projectId: entry['projectId'] as String?,
  persona: _persona(entry['persona']),
  usd: (entry['usd'] as num).toDouble(),
);

DailyReport _report(_Json report) => DailyReport(
  day: report['day'] as String,
  movedForward: report['movedForward'] as int,
  waitingForDidi: report['waitingForDidi'] as int,
  spentUsd: (report['spentUsd'] as num).toDouble(),
  scan: report['scan'] as String,
);

LogEvent _event(_Json event) => LogEvent(
  id: event['id'] as String,
  at: DateTime.parse(event['at'] as String),
  area: _named(LogArea.values, event['area'], otherwise: LogArea.system),
  level: _named(LogLevel.values, event['level'], otherwise: LogLevel.warning),
  text: event['text'] as String,
  details: (event['details'] as Map).cast(),
);

/// [workspace] with a main chat that opens on what needs Didi, a thread for each work, and the
/// answers to what was [asked].
Workspace withConversations(Workspace workspace, List<Asked> asked) {
  Conversation conversation(String id, List<Message> opening) => Conversation([
    ...opening,
    for (final (index, question) in asked.indexed)
      if (question.conversationId == id) ...[
        DidiMessage('asked-$index', question.text),
        ..._saidByForeman('answer-$index', question.reply),
      ],
  ]);

  return workspace.copyWith(
    conversations: {
      mainChat: conversation(
        mainChat,
        _saidByForeman('opening', whatNeedsDidi(workspace)),
      ),
      for (final Work(:id) in workspace.works)
        id: conversation(id, [
          PersonaMessage('card-$id', Persona.foreman, card: WorkCardRef(id)),
        ]),
    },
  );
}

List<Message> _saidByForeman(String id, StandingReply reply) => [
  PersonaMessage(id, Persona.foreman, text: reply.text),
  for (final (index, card) in reply.cards.indexed)
    PersonaMessage('$id-$index', Persona.foreman, card: card),
];
