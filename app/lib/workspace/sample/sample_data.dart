import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/sample/script.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';

// The sample workspace: made-up work, costs, reports and log lines around a given moment.

const _projects = [
  Project(
    id: 'foreman-app',
    name: 'foreman-app',
    repository: 'didi-build/foreman-app',
    holdsPersonalData: true,
    packageRegistries: ['npm'],
    hosting: 'Cloudflare',
    hasFileStorage: false,
    canArchive: true,
    memory: 'You prefer the smallest first version. Costs are shown in small print.',
    health: Health(
      mainPasses: true,
      pullRequests: [
        PullRequest(
          number: 71,
          title: 'build(deps): Bump the actions-patch group with 2 updates',
          isUpdate: true,
          passes: true,
        ),
        PullRequest(
          number: 72,
          title: 'build(deps): Bump the npm-minor group with 3 updates',
          isUpdate: true,
          passes: true,
        ),
      ],
      securityHoles: 0,
      codeFindings: 0,
    ),
  ),
  Project(
    id: 'form-trial',
    name: 'form-trial',
    repository: 'didi-build/form-trial',
    holdsPersonalData: true,
    packageRegistries: ['npm'],
    hosting: 'Cloudflare',
    hasFileStorage: false,
    canArchive: true,
    memory: 'You already decided against accounts for visitors.',
    health: Health(
      mainPasses: true,
      pullRequests: [
        PullRequest(
          number: 35,
          title: 'build(deps-dev): Bump the npm-minor group with 4 updates',
          isUpdate: true,
          passes: false,
        ),
        PullRequest(
          number: 36,
          title: 'build(deps): Bump the actions-patch group with 2 updates',
          isUpdate: true,
          passes: true,
        ),
      ],
      securityHoles: 0,
      codeFindings: null,
    ),
  ),
  Project(
    id: 'launchpad',
    name: 'launchpad',
    repository: 'didi-build/launchpad',
    holdsPersonalData: false,
    packageRegistries: [],
    hosting: 'Cloudflare',
    hasFileStorage: false,
    canArchive: true,
    health: Health(
      mainPasses: true,
      pullRequests: [],
      securityHoles: 0,
      codeFindings: 0,
    ),
  ),
];

const _personaShare = {
  Persona.developer: 0.46,
  Persona.quality: 0.22,
  Persona.designer: 0.18,
  Persona.product: 0.14,
};

/// What each project spent per day, oldest day first.
const _dailySpend = {
  'foreman-app': [0.6, 0.35, 0.8, 0.1, 0.2, 0.75, 0.4],
  'form-trial': [0.3, 0.17, 0.34, 0.06, 0.1, 0.35, 0.2],
  'launchpad': [0.2, 0.1, 0.2, 0.04, 0.05, 0.19, 0.12],
};

List<CostEntry> _costs(String today) => [
  for (final (index, day) in weekEnding(today).indexed)
    for (final MapEntry(key: projectId, value: spend) in _dailySpend.entries)
      for (final MapEntry(key: persona, value: share) in _personaShare.entries)
        CostEntry(
          day: day,
          projectId: projectId,
          persona: persona,
          usd: spend[index] * share,
        ),
];

/// Dollars a day for each model, repeated over the thirty days, with the requests for a dollar.
const _modelSpend = [
  ('deepseek-ai/DeepSeek-V4-Pro', [0.4, 0.9, 0.0, 1.5, 0.7, 0.0, 0.8], 320),
  ('Qwen/Qwen3-Coder-480B', [1.0, 0.2, 0.0, 0.6, 1.9, 0.0, 0.0], 450),
  ('MiniMaxAI/MiniMax-M3', [0.0, 0.3, 0.0, 0.5, 0.0, 0.0, 0.1], 700),
  ('moonshotai/Kimi-K2.6', [0.2, 0.0, 0.0, 0.1, 0.3, 0.0, 0.2], 260),
  ('zai-org/GLM-5.3', [0.0, 0.0, 0.0, 0.2, 0.0, 0.0, 0.0], 400),
];

const _servers = [
  Server(
    id: 'platform',
    name: 'Platform server',
    detail: "Always on. It runs Foreman's own services.",
    cpus: 2,
    memoryGb: 4,
    diskGb: 80,
    region: 'Toronto',
    usdPerMonth: 24,
    runs: [
      ServerPart(name: 'app-server', detail: "this app's data and the chat"),
      ServerPart(name: 'chat-proxy', detail: "the chat's way to its model"),
      ServerPart(name: 'google-proxy', detail: "the sign-in's way to Google"),
      ServerPart(
        name: 'state-api',
        detail: 'what the agents may read and record',
      ),
      ServerPart(name: 'github-receiver', detail: 'news from GitHub'),
      ServerPart(
        name: 'windmill-proxy',
        detail: "the services' way to Windmill",
      ),
      ServerPart(name: 'run-watcher', detail: 'notices when an agent run ends'),
      ServerPart(name: 'cloudflared', detail: 'the way in from the internet'),
    ],
  ),
  Server(
    id: 'agents',
    name: 'Agents server',
    detail: 'Works only while a run is going, and is paid for all month.',
    cpus: 2,
    memoryGb: 4,
    diskGb: 80,
    region: 'Toronto',
    usdPerMonth: 24,
    runs: [
      ServerPart(
        name: 'Agent runs',
        detail: 'Developer, Quality, Designer and the others',
      ),
      ServerPart(
        name: 'Weekly model test',
        detail: 'the same cases for every model',
      ),
      ServerPart(
        name: 'Code summaries',
        detail: "the map of a project's code for the agents",
      ),
    ],
  ),
];

HostingBill _hostingBill(String today) => HostingBill(
  month: today.substring(0, 7),
  usd: 38.42,
  taxUsd: 4.42,
  billedThrough: DateTime.parse('${today}T06:42:00Z'),
);

/// A week in steps of three hours. The agents' server works in the middle of the day.
Map<String, List<ServerStep>> _serverUse(String today) {
  final end = DateTime.parse('${today}T11:00:00');
  ServerStep step(int index, double memoryGb, double idle) => ServerStep(
    at: end.subtract(Duration(hours: 3 * (55 - index))),
    memoryGb: memoryGb,
    idle: idle,
  );
  return {
    'platform': [
      for (var index = 0; index < 56; index++)
        step(index, 1.6 + (index % 5) * 0.04, 0.91),
    ],
    'agents': [
      for (var index = 0; index < 56; index++)
        if (index % 8 case 4 || 5 when index % 24 > 8)
          step(index, 2.9 + (index % 3) * 0.2, 0.42)
        else
          step(index, 1.1 + (index % 3) * 0.03, 0.93),
    ],
  };
}

Usage _usage(String today) {
  final used = [
    for (final (index, day) in usageDaysEnding(today).indexed)
      for (final (model, spend, requests) in _modelSpend)
        if (spend[index % spend.length] case final usd when usd > 0)
          (
            day: day,
            model: model,
            usd: usd,
            requests: (usd * requests).round(),
          ),
  ];
  return Usage(
    bills: const [
      FixedBill(
        id: digitalOcean,
        name: 'DigitalOcean',
        detail: 'two servers',
        usdPerMonth: 54.24,
      ),
      FixedBill(
        id: 'cloudflare',
        name: 'Cloudflare',
        detail: 'the Workers plan',
        usdPerMonth: 5,
      ),
    ],
    billedThrough: usageDaysEnding(today)[usageDays - 2],
    servers: _servers,
    hostingBill: _hostingBill(today),
    serverUse: _serverUse(today),
    models: [
      for (final (:day, :model, :usd, :requests) in used)
        ModelUse(
          day: day,
          model: model,
          usd: usd,
          requests: requests,
          inputTokens: (usd * 8000000).round(),
          cachedTokens: (usd * 7400000).round(),
          outputTokens: (usd * 80000).round(),
        ),
    ],
    byProject: [
      for (final (:day, :model, :usd, :requests) in used)
        for (final MapEntry(key: projectId, value: share)
            in _projectShare.entries)
          ProjectModelUse(
            projectId: projectId,
            day: day,
            model: model,
            usd: usd * share,
            requests: (requests * share).round(),
            inputTokens: (usd * share * 8000000).round(),
            cachedTokens: (usd * share * 7400000).round(),
            outputTokens: (usd * share * 80000).round(),
          ),
    ],
  );
}

/// What Quality passed and sent back in each of twelve weeks.
const _reviews = [
  (2, 1),
  (3, 1),
  (1, 2),
  (4, 0),
  (2, 3),
  (5, 2),
  (3, 4),
  (6, 3),
  (4, 2),
  (7, 1),
  (5, 3),
  (4, 1),
];

Team _team(String today) => Team(
  reviews: [
    for (final (index, (passed, sentBack)) in _reviews.indexed)
      WeekReviews(
        week: weeksEnding(today, _reviews.length)[index],
        passed: passed,
        sentBack: sentBack,
      ),
  ],
  runs: const [
    PersonaRuns(
      persona: Persona.developer,
      model: 'deepseek-ai/DeepSeek-V4-Pro',
      finished: 34,
      ended: 38,
      usd: 9.4,
    ),
    PersonaRuns(
      persona: Persona.developer,
      model: 'Qwen/Qwen3-Coder-480B',
      finished: 31,
      ended: 52,
      usd: 7.1,
    ),
    PersonaRuns(
      persona: Persona.designer,
      model: 'MiniMaxAI/MiniMax-M3',
      finished: 18,
      ended: 21,
      usd: 3.9,
    ),
    PersonaRuns(
      persona: Persona.product,
      model: 'moonshotai/Kimi-K2.6',
      finished: 36,
      ended: 40,
      usd: 2.2,
    ),
    PersonaRuns(
      persona: Persona.quality,
      model: 'deepseek-ai/DeepSeek-V4-Pro',
      finished: 69,
      ended: 71,
      usd: 8.6,
    ),
  ],
  modelTests: _modelTests(today),
);

const _deepSeekPro = 'deepseek-ai/DeepSeek-V4-Pro-0813';
const _deepSeekFlash = 'deepseek-ai/DeepSeek-V4.1-Flash-1017';
const _kimi = 'moonshotai/Kimi-K2.6';
const _miMo = 'XiaomiMiMo/MiMo-V2.6-Pro';
const _glm = 'zai-org/GLM-5.3-Flash';
const _qwen = 'Qwen/Qwen3-Coder-480B-A35B-Instruct-Turbo';
const _miniMax = 'MiniMaxAI/MiniMax-M3';

/// The right answers of each week's test, of 7 reviews, 3 plans and 2 decisions a round. The
/// newest week has 2 rounds. The null is a test that failed.
const _testWeeks = [
  (rounds: 1, pro: (5, 2, 2), flash: (5, 2, 2), kimi: (6, 3, 1), claude: true),
  (rounds: 1, pro: (6, 2, 2), flash: (5, 2, 2), kimi: (7, 3, 1), claude: false),
  (rounds: 1, pro: (5, 2, 2), flash: (5, 2, 2), kimi: (6, 3, 1), claude: false),
  (rounds: 1, pro: (4, 2, 1), flash: (7, 2, 2), kimi: (6, 3, 1), claude: true),
  null,
  (
    rounds: 3,
    pro: (11, 5, 4),
    flash: (19, 6, 5),
    kimi: (16, 8, 3),
    claude: false,
  ),
  (
    rounds: 2,
    pro: (7, 4, 3),
    flash: (14, 5, 3),
    kimi: (13, 6, 2),
    claude: false,
  ),
];

ModelTests _modelTests(String today) => ModelTests(
  weeks: [
    for (final (index, test) in _testWeeks.indexed)
      TestWeek(
        week: weeksEnding(today, _testWeeks.length)[index],
        results: [
          if (test case (
            :final rounds,
            :final pro,
            :final flash,
            :final kimi,
            :final claude,
          )) ...[
            ..._tested(_deepSeekPro, pro, rounds: rounds, usd: 0.79),
            ..._tested(_deepSeekFlash, flash, rounds: rounds, usd: 0.02),
            ..._tested(_kimi, kimi, rounds: rounds, usd: 0.28),
            if (index == _testWeeks.length - 1) ..._builders,
            if (claude)
              ..._tested(
                'claude-opus-5-5',
                (7, 3, 2),
                rounds: 1,
                usd: 2.1,
                isBaseline: true,
              ),
          ],
        ],
      ),
  ],
  choices: {
    for (final job in [TestedJob.reviews, TestedJob.plans, TestedJob.decisions])
      job: const {_deepSeekPro, _deepSeekFlash, _kimi},
    TestedJob.chat: const {_deepSeekPro, _deepSeekFlash, _kimi, _miMo, _glm},
    for (final job in [TestedJob.code, TestedJob.servers, TestedJob.designs])
      job: const {_kimi, _miMo, _glm, _qwen, _miniMax},
  },
  inUse: const {
    TestedJob.reviews: _deepSeekPro,
    TestedJob.plans: _kimi,
    TestedJob.decisions: _deepSeekPro,
    TestedJob.chat: _deepSeekPro,
    TestedJob.code: _qwen,
    TestedJob.servers: _qwen,
    TestedJob.designs: _miniMax,
  },
);

/// The first week's test of the chat and the builders, close to Foreman's own trial.
final _builders = [
  for (final (job, model, correct, total, usd) in [
    (TestedJob.chat, _deepSeekPro, 36, 39, 0.078),
    (TestedJob.chat, _miMo, 38, 39, 0.031),
    (TestedJob.chat, _deepSeekFlash, 34, 39, 0.004),
    (TestedJob.chat, _glm, 34, 39, 0.016),
    (TestedJob.chat, _kimi, 37, 39, 0.18),
    (TestedJob.code, _qwen, 4, 6, 0.18),
    (TestedJob.code, _miMo, 6, 6, 0.14),
    (TestedJob.code, _miniMax, 5, 6, 0.11),
    (TestedJob.code, _glm, 3, 6, 0.03),
    (TestedJob.servers, _qwen, 5, 6, 0.18),
    (TestedJob.servers, _miMo, 5, 6, 0.13),
    (TestedJob.servers, _miniMax, 5, 6, 0.12),
    (TestedJob.servers, _glm, 4, 6, 0.03),
    (TestedJob.designs, _miniMax, 2, 3, 0.16),
    (TestedJob.designs, _glm, 2, 3, 0.04),
    (TestedJob.designs, _miMo, 1, 3, 0.12),
  ])
    ModelTestResult(
      job: job,
      model: model,
      correct: correct,
      total: total,
      usd: usd,
    ),
];

/// One model's results, with [usd] for a round spread over the answers.
List<ModelTestResult> _tested(
  String model,
  (int, int, int) correct, {
  required int rounds,
  required double usd,
  bool isBaseline = false,
}) => [
  for (final (job, right, cases) in [
    (TestedJob.reviews, correct.$1, 7),
    (TestedJob.plans, correct.$2, 3),
    (TestedJob.decisions, correct.$3, 2),
  ])
    ModelTestResult(
      job: job,
      model: model,
      correct: right,
      total: cases * rounds,
      usd: usd * rounds * cases / 12,
      isBaseline: isBaseline,
    ),
];

/// One sample work, with the first two messages of its thread.
class _Sample {
  const _Sample({
    required this.id,
    required this.projectId,
    required this.title,
    required this.team,
    required this.settled,
    required this.idea,
    required this.reply,
    this.doneTasks,
    this.designs,
    this.waitsOn = const [],
  });

  final String id;
  final String projectId;
  final String title;
  final List<Persona> team;
  final String settled;
  final String idea;
  final String reply;

  /// Null when the build is finished, or has not started.
  final int? doneTasks;
  final List<String>? designs;

  /// Didi approved it, and it starts once these are done.
  final List<Blocker> waitsOn;

  Work get work {
    final choices = [Settled(Persona.product, settled)];
    final isWaiting = waitsOn.isNotEmpty;
    final steps = stepsFor(team: team, settled: choices);
    return Work(
      id: id,
      projectId: projectId,
      title: title,
      stage: doneTasks == null && !isWaiting
          ? WorkStage.done
          : WorkStage.building,
      planVersion: 1,
      team: team,
      settled: choices,
      steps: isWaiting
          ? const []
          : atTask(steps, doneTasks ?? taskCount(steps)),
      waitsOn: waitsOn,
      need: designs == null ? null : DesignPick(designs!),
      canClose: doneTasks != null,
    );
  }

  Conversation get thread => Conversation([
    DidiMessage('$id-idea', idea),
    PersonaMessage('$id-reply', Persona.product, text: reply),
    PersonaMessage('$id-card', Persona.foreman, card: WorkCardRef(id)),
  ]);
}

const _samples = [
  _Sample(
    id: 'how-it-works',
    projectId: 'form-trial',
    title: 'Add a How it works section',
    team: [Persona.product, Persona.designer],
    settled: 'Three short steps under the headline',
    idea: 'Can we show how the form works on the landing page?',
    reply: 'Yes. Three short steps under the headline should do it.',
    doneTasks: 7,
    designs: ['One step at a time', 'Three in a row'],
  ),
  _Sample(
    id: 'dark-theme',
    projectId: 'launchpad',
    title: 'Dark theme',
    team: [Persona.product, Persona.designer, Persona.developer],
    settled: 'Follows the phone setting',
    idea: 'New projects should have a dark theme',
    reply: 'It will follow the phone setting.',
    doneTasks: 9,
  ),
  _Sample(
    id: 'theme-switch',
    projectId: 'launchpad',
    title: 'Theme switch in the header',
    team: [Persona.product, Persona.designer, Persona.developer],
    settled: 'Light, dark or as the phone says',
    idea: 'Let people switch the theme themselves',
    reply: 'It needs the dark theme first, so it starts when that is done.',
    waitsOn: [Blocker(workId: 'dark-theme', title: 'Dark theme')],
  ),
  _Sample(
    id: 'weekly-cost',
    projectId: 'foreman-app',
    title: 'Weekly cost summary',
    team: [Persona.product, Persona.developer, Persona.quality],
    settled: 'One number every Monday',
    idea: 'I want to know what a week costs',
    reply: 'One number every Monday, then.',
    doneTasks: 10,
  ),
  _Sample(
    id: 'thank-you',
    projectId: 'form-trial',
    title: 'Thank you page',
    team: [
      Persona.product,
      Persona.designer,
      Persona.developer,
      Persona.quality,
    ],
    settled: 'Shows after someone sends the form',
    idea: 'Say thank you after the form',
    reply: 'It shows right after someone sends it.',
  ),
  _Sample(
    id: 'running-cost',
    projectId: 'foreman-app',
    title: 'Running cost in chats',
    team: [Persona.product, Persona.developer, Persona.quality],
    settled: 'Shows the cost so far',
    idea: 'Show what a chat costs',
    reply: 'Small print, always there.',
  ),
];

const _mainConversation = Conversation([
  DidiMessage(
    'main-idea',
    'Can we show how the form works on the landing page?',
  ),
  PersonaMessage(
    'main-planned',
    Persona.foreman,
    text:
        'The team planned it, and the Designer has two versions for you. Pick one and I will '
        'build it.',
    card: WorkCardRef('how-it-works'),
  ),
]);

List<LogEvent> _log(DateTime now) {
  LogEvent event(
    int minutesAgo,
    LogArea area,
    LogLevel level,
    String text,
    Map<String, String> details,
  ) => LogEvent(
    id: 'sample-$minutesAgo',
    at: now.subtract(Duration(minutes: minutesAgo)),
    area: area,
    level: level,
    text: text,
    details: details,
  );
  return [
    event(6, LogArea.github, LogLevel.ok, 'pull request checks passed', {
      'repository': 'foreman-app',
      'checks': '6 of 6',
    }),
    event(
      19,
      LogArea.run,
      LogLevel.error,
      'developer run stopped: out of turns',
      {
        'run': 'sample-run-2',
        'item': 'Dark theme',
        'outcome': 'budget_exceeded',
        'turns': '100 of 100',
        'cost': r'$0.22',
      },
    ),
    event(
      20,
      LogArea.system,
      LogLevel.ok,
      'item returned to building, try 2 of 3',
      {'item': 'Dark theme', 'move': 'in_progress > in_progress'},
    ),
    event(
      47,
      LogArea.system,
      LogLevel.warning,
      'model provider busy, waited 60 s',
      {'run': 'sample-run-2', 'status': '429', 'retries': '1 of 3'},
    ),
    event(126, LogArea.github, LogLevel.ok, 'deployed to staging', {
      'repository': 'form-trial',
      'seconds': '41',
    }),
  ];
}

/// Each day's report, oldest first: what moved forward, what waited, how much of that held work up
/// and for how many hours, and what was spent. The first five did not count how long yet.
const _reportNumbers = [
  (3, 0, null, null, 0.9),
  (5, 2, null, null, 1.4),
  (1, 3, null, null, 0.4),
  (0, 3, null, null, 0.1),
  (1, 1, null, null, 0.2),
  (6, 1, 0, 5, 1.8),
  (4, 2, 1, 20, 1.1),
  (2, 4, 2, 44, 0.7),
  (0, 5, 3, 68, 0.1),
  (3, 3, 1, 30, 0.8),
  (7, 1, 0, 4, 2.3),
  (5, 1, 1, 9, 1.6),
  (4, 2, 1, 27, 0.35),
  (2, 1, 1, 51, 1.29),
];

/// Newest first.
List<DailyReport> _reports(String today) => [
  for (final (index, day) in daysEnding(today, _reportNumbers.length).indexed)
    if (_reportNumbers[index] case (
      final moved,
      final waiting,
      final blocking,
      final hours,
      final spent,
    ))
      DailyReport(
        day: day,
        movedForward: moved,
        waitingForDidi: waiting,
        blockingForDidi: blocking,
        longestWait: hours == null ? null : Duration(hours: hours),
        spentUsd: spent,
        scan: day == today ? '1 finding, already on the list' : 'Nothing found',
      ),
].reversed.toList();

/// Each project's share of what the models cost. The rest is the weekly model test.
const _projectShare = {
  'foreman-app': 0.5,
  'form-trial': 0.25,
  'launchpad': 0.1,
  null: 0.05,
};

Workspace createSampleWorkspace(DateTime now) {
  final today = dayOf(now);
  return Workspace(
    today: today,
    projects: _projects,
    works: [for (final sample in _samples) sample.work],
    conversations: {
      mainChat: _mainConversation,
      for (final sample in _samples) sample.id: sample.thread,
    },
    settings: const OverallSettings(
      paused: false,
      stuckAfterMinutes: 60,
      failedTries: 3,
      dailySpendUsd: 25,
      docsSites: 14,
    ),
    pausedProjectIds: const {},
    costs: _costs(today),
    reports: _reports(today),
    log: _log(now),
    usage: _usage(today),
    team: _team(today),
  );
}
