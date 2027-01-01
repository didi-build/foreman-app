import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';

// What Foreman's service sends (its ADR 0126 and 0128, src/core/app-workspace.ts and app-chats.ts
// there), and how it becomes the app's own workspace.

typedef _Json = Map<String, dynamic>;

Workspace readServiceAnswer(Map<String, dynamic> sent) {
  final works = _each(
    sent['works'],
    (work) => _work(work, answerPage: sent['answerPage'] as String),
  );
  final projects = _each(sent['projects'], _project);
  final stored = sent['conversations'] as _Json? ?? const {};
  return Workspace(
    today: sent['today'] as String,
    projects: [
      for (final project in projects)
        if (project.archivedOn == null) project,
    ],
    archived: [
      for (final project in projects)
        if (project.archivedOn != null) project,
    ],
    works: works,
    conversations: {
      mainChat: const Conversation([]),
      // Work that was planned outside the chat has no conversation there.
      for (final Work(:id) in works)
        id: const Conversation([], takesMessages: false),
      for (final MapEntry(key: id, value: conversation) in stored.entries)
        id: _conversation(conversation as _Json),
    },
    settings: _settings(sent['settings'] as _Json),
    pausedProjectIds: {
      for (final project in _each(sent['projects'], (project) => project))
        if (project['paused'] == true) project['id'] as String,
    },
    costs: _each(sent['costs'], _cost),
    reports: _each(sent['reports'], _report),
    log: _each(sent['log'], _event),
    usage: _usage(sent['usage'] as _Json?),
    team: _team(sent['team'] as _Json?),
  );
}

/// A page of older messages.
({List<Message> messages, bool hasOlder}) readOlderMessages(
  Map<String, dynamic> sent,
) => (
  messages: _each(sent['messages'], _message),
  hasOlder: sent['hasOlder'] as bool,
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
  repository: project['repository'] as String?,
  // A service that is older than the app does not send the name at all.
  canArchive: project.containsKey('archivedAt'),
  archivedOn: _dayOf(project['archivedAt']),
  health: switch (project['health']) {
    final _Json health => _health(health),
    _ => null,
  },
);

Health _health(_Json health) => Health(
  mainPasses: health['mainPasses'] as bool?,
  pullRequests: _each(
    health['pullRequests'],
    (pull) => PullRequest(
      number: pull['number'] as int,
      title: pull['title'] as String,
      isUpdate: pull['isUpdate'] as bool,
      passes: pull['passes'] as bool?,
    ),
  ),
  securityHoles: health['securityHoles'] as int?,
  codeFindings: health['codeFindings'] as int?,
);

/// The day on Didi's own phone.
String? _dayOf(Object? moment) => switch (moment) {
  final String moment => localDayOf(DateTime.parse(moment)),
  _ => null,
};

Work _work(_Json work, {required String answerPage}) {
  final team = [for (final name in work['team'] as List) _persona(name)];
  final plan = work['plan'] as _Json?;
  final needs = (work['needs'] as List).cast<_Json>();
  final stage = _named(
    WorkStage.values,
    work['stage'],
    otherwise: WorkStage.planning,
  );
  final waitsOn = _each(work['waitsOn'], _blocker);
  return Work(
    id: work['id'] as String,
    projectId: work['projectId'] as String,
    title: work['title'] as String,
    stage: stage,
    waitsOn: waitsOn,
    working: work['working'] as bool,
    planVersion: plan?['version'] as int? ?? 0,
    plan: plan == null
        ? null
        : WorkPlan(
            hash: plan['hash'] as String,
            plan: plan['plan'] as String,
            productDirection: plan['productDirection'] as String,
          ),
    chatCostUsd: (work['chatCostUsd'] as num?)?.toDouble(),
    team: team.isEmpty ? const [Persona.foreman] : team,
    settled: _each(
      work['settled'],
      (settled) =>
          Settled(_persona(settled['persona']), settled['text'] as String),
    ),
    steps: _each(work['steps'], _step),
    need:
        _need(needs, answerPage) ??
        (stage == WorkStage.building ? _stoppedBlocker(waitsOn) : null),
    hasNewAnswer: needs.any(_isAnswered),
    closed: switch (work['closed']) {
      {
        'mark': final String mark,
        'at': final String at,
        'reason': final String reason,
      } =>
        Closed(
          mark == 'already_done' ? CloseMark.alreadyDone : CloseMark.wontDo,
          on: _dayOf(at)!,
          reason: reason,
        ),
      _ => null,
    },
    canClose: work['canClose'] == true,
  );
}

Blocker _blocker(_Json wait) => Blocker(
  workId: wait['workId'] as String,
  title: wait['title'] as String,
  ended: wait['ended'] as bool,
);

/// Before "Build it" there is nothing to start yet, so nothing to ask Didi.
Need? _stoppedBlocker(List<Blocker> waitsOn) {
  final ended = [
    for (final Blocker(:title, :ended) in waitsOn)
      if (ended) title,
  ];
  return ended.isEmpty ? null : StoppedBlocker(ended);
}

/// Didi's answer is stored, and Foreman's runner has not taken it yet.
bool _isAnswered(_Json need) =>
    (need['request'] as _Json?)?['answered'] == true;

/// A service that is older than the app sends no `card`. Didi then answers in Windmill.
Request _request(_Json need) {
  final request = need['request'] as _Json? ?? const {};
  final card = request['card'] as _Json? ?? const {};
  return Request(
    id: need['id'] as String,
    persona: _persona(card['from'] ?? need['persona']),
    question: card['question'] as String? ?? need['text'] as String,
    why: card['why'] as String? ?? '',
    suggestion: card['suggestion'] as String?,
    options: _each(
      card['choices'],
      (option) => AnswerOption(
        label: option['label'] as String,
        effect: option['effect'] as String,
        choice: option['choice'] as String,
        options: (option['options'] as List).cast(),
        hint: option['hint'] as String,
        defaultWords: option['defaultWords'] as String?,
      ),
    ),
    readTitle: card['readTitle'] as String? ?? 'Read more',
    about: _each(
      request['about'],
      (part) => (title: part['title'] as String, text: part['text'] as String),
    ),
    link: switch (request['link']) {
      {'title': final String title, 'url': final String url} => (
        title: title,
        page: Uri.parse(url),
      ),
      _ => null,
    },
  );
}

/// What a work waits for. Its open requests come first: they stop a build, a thread only waits.
Need? _need(List<_Json> needs, String answerPage) {
  bool isInThread(_Json need) =>
      need['kind'] == 'question' || need['kind'] == 'approval';

  final requests = [
    for (final need in needs)
      if (!isInThread(need) && !_isAnswered(need)) _request(need),
  ];
  if (requests.isNotEmpty) {
    return OpenRequests(requests, answerPage: answerPage);
  }
  return switch (needs.where(isInThread).firstOrNull) {
    null => null,
    {'kind': 'approval'} => const PlanApproval(),
    final question => Question(
      _persona(question['persona']),
      question['text'] as String,
    ),
  };
}

Conversation _conversation(_Json conversation) => Conversation(
  _each(conversation['messages'], _message),
  hasOlder: conversation['hasOlder'] as bool,
  typing: switch (conversation['typing']) {
    null => null,
    final name => _persona(name),
  },
);

Message _message(_Json message) {
  final id = message['id'] as String;
  return switch (message['kind']) {
    'didi' => DidiMessage(id, message['text'] as String),
    'joined' => JoinedMessage(
      id,
      _persona(message['persona']),
      message['reason'] as String,
    ),
    'failed' => FailedMessage(id, switch (message['failure']) {
      'refused' => AnswerFailure.refused,
      'no_model' => AnswerFailure.noModel,
      'unusable' => AnswerFailure.unusable,
      'too_long' => AnswerFailure.tooLong,
      _ => AnswerFailure.unreachable,
    }),
    _ => PersonaMessage(
      id,
      _persona(message['persona']),
      text: switch (message['text']) {
        final String text when text.isNotEmpty => text,
        _ => null,
      },
      choices: switch (message['choices']) {
        final _Json choices => Choices(
          (choices['options'] as List).cast(),
          recommended: choices['recommended'] as int?,
          answered: choices['answered'] as bool,
        ),
        _ => null,
      },
      card: switch (message['card']) {
        {'kind': 'work', 'workId': final String workId} => WorkCardRef(workId),
        {'kind': 'cost'} => const CostCardRef(),
        final _Json card when card['kind'] == 'newProject' => _newProject(card),
        final _Json card when card['kind'] == 'drawing' => _drawing(card),
        _ => null,
      },
    ),
  };
}

Drawing _drawing(_Json card) => Drawing(
  title: card['title'] as String,
  height: (card['height'] as num).toDouble(),
  parts: _each(
    card['parts'],
    (part) => DrawingPart(
      part['name'] as String,
      choices: (part['choices'] as List).cast(),
      first: part['first'] as int,
    ),
  ),
  picked: (card['picked'] as List?)?.cast(),
  isReplaced: card['replaced'] as bool,
);

NewProject _newProject(_Json card) {
  final problem = card['problem'] as _Json?;
  return NewProject(
    name: card['name'] as String,
    purpose: card['purpose'] as String,
    address: card['address'] as String,
    holdsPersonalData: card['holdsPersonalData'] as bool,
    storesFiles: card['storesFiles'] as bool,
    // A state from a newer Foreman offers no button.
    state: _named(
      NewProjectState.values,
      card['state'],
      otherwise: NewProjectState.making,
    ),
    parts: _each(
      card['steps'],
      (step) =>
          ProjectPart(step['title'] as String, done: step['done'] as bool),
    ),
    problem: problem?['text'] as String? ?? '',
    canTryAgain: problem?['canTryAgain'] as bool? ?? false,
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

Usage? _usage(_Json? usage) => usage == null
    ? null
    : Usage(
        models: _each(usage['models'], _modelUse),
        bills: _each(usage['bills'] ?? const [], _fixedBill),
        billedThrough: usage['billedThrough'] as String?,
        servers: _each(usage['servers'] ?? const [], _server),
        byProject: _each(usage['byProject'] ?? const [], _projectUse),
        hostingBill: switch (usage['hostingBill']) {
          final _Json bill => HostingBill(
            month: bill['month'] as String,
            usd: (bill['usd'] as num).toDouble(),
            taxUsd: (bill['taxUsd'] as num).toDouble(),
            billedThrough: DateTime.parse(bill['billedThrough'] as String),
          ),
          _ => null,
        },
        serverUse: {
          for (final use in _each(usage['serverUse'] ?? const [], (use) => use))
            use['server'] as String: _each(
              use['steps'],
              (step) => ServerStep(
                at: DateTime.parse(step['at'] as String),
                memoryGb: (step['memoryGb'] as num).toDouble(),
                idle: (step['idle'] as num).toDouble(),
              ),
            ),
        },
      );

Server _server(_Json server) => Server(
  id: server['id'] as String,
  name: server['name'] as String,
  detail: server['detail'] as String,
  cpus: server['cpus'] as int,
  memoryGb: server['memoryGb'] as int,
  diskGb: server['diskGb'] as int,
  region: server['region'] as String,
  usdPerMonth: (server['usdPerMonth'] as num).toDouble(),
  runs: _each(
    server['runs'],
    (part) => ServerPart(
      name: part['name'] as String,
      detail: part['detail'] as String,
    ),
  ),
);

FixedBill _fixedBill(_Json bill) => FixedBill(
  id: bill['id'] as String,
  name: bill['name'] as String,
  detail: bill['detail'] as String,
  usdPerMonth: (bill['usdPerMonth'] as num).toDouble(),
);

Team? _team(_Json? team) => team == null
    ? null
    : Team(
        reviews: _each(
          team['reviews'],
          (week) => WeekReviews(
            week: week['week'] as String,
            passed: week['passed'] as int,
            sentBack: week['sentBack'] as int,
          ),
        ),
        runs: _each(
          team['runs'],
          (runs) => PersonaRuns(
            persona: _persona(runs['persona']),
            model: runs['model'] as String,
            finished: runs['finished'] as int,
            ended: runs['ended'] as int,
            usd: (runs['usd'] as num).toDouble(),
          ),
        ),
        modelTests: team['modelTestWeeks'] == null ? null : _modelTests(team),
      );

/// The jobs by the names that Foreman gives them.
const testedJobs = {
  'qa': TestedJob.reviews,
  'triage': TestedJob.plans,
  'council': TestedJob.decisions,
  'chat': TestedJob.chat,
  'developer': TestedJob.code,
  'platform': TestedJob.servers,
  'designer': TestedJob.designs,
};

ModelTests _modelTests(_Json team) => ModelTests(
  weeks: _each(
    team['modelTestWeeks'],
    (week) => TestWeek(
      week: week['week'] as String,
      results: [
        for (final result in _each(week['results'], (result) => result))
          // A job this version does not know yet is left out.
          if (testedJobs[result['job']] case final job?)
            ModelTestResult(
              job: job,
              model: result['model'] as String,
              isBaseline: result['baseline'] as bool,
              correct: result['correct'] as int,
              total: result['total'] as int,
              usd: (result['usd'] as num).toDouble(),
            ),
      ],
    ),
  ),
  choices: {
    for (final MapEntry(key: name, value: job) in testedJobs.entries)
      job: {
        for (final choice in _each(
          team['modelChoices'] ?? const <Object?>[],
          (choice) => choice,
        ))
          if (choice['job'] == name) choice['model'] as String,
      },
  },
  inUse: {
    for (final used in _each(team['modelsInUse'], (used) => used))
      ?testedJobs[used['job']]: used['model'] as String,
  },
);

ProjectModelUse _projectUse(_Json use) {
  final ModelUse(
    :day,
    :model,
    :usd,
    :requests,
    :inputTokens,
    :cachedTokens,
    :outputTokens,
  ) = _modelUse(
    use,
  );
  return ProjectModelUse(
    projectId: use['projectId'] as String?,
    day: day,
    model: model,
    usd: usd,
    requests: requests,
    inputTokens: inputTokens,
    cachedTokens: cachedTokens,
    outputTokens: outputTokens,
  );
}

ModelUse _modelUse(_Json use) => ModelUse(
  day: use['day'] as String,
  model: use['model'] as String,
  usd: (use['usd'] as num).toDouble(),
  requests: (use['requests'] as num).toInt(),
  inputTokens: (use['inputTokens'] as num).toInt(),
  cachedTokens: (use['cachedTokens'] as num).toInt(),
  outputTokens: (use['outputTokens'] as num).toInt(),
);

DailyReport _report(_Json report) => DailyReport(
  day: report['day'] as String,
  movedForward: report['movedForward'] as int,
  waitingForDidi: report['waitingForDidi'] as int,
  blockingForDidi: report['blockingForDidi'] as int?,
  longestWait: switch (report['longestWaitMinutes']) {
    final int minutes => Duration(minutes: minutes),
    _ => null,
  },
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
