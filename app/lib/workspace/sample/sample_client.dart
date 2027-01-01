import 'dart:async';
import 'dart:developer' as developer;

import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/sample/sample_data.dart';
import 'package:foreman_app/workspace/sample/sample_team_guide.dart';
import 'package:foreman_app/workspace/sample/script.dart';
import 'package:foreman_app/workspace/standing_answers.dart';
import 'package:foreman_app/workspace/team_guide.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';

class SamplePace {
  const SamplePace({required this.typing, required this.task});

  /// How a person would follow it on a phone.
  static const phone = SamplePace(
    typing: Duration(milliseconds: 550),
    task: Duration(milliseconds: 2200),
  );

  /// How long a persona takes to write a message.
  final Duration typing;

  /// The time between a build's tasks, or null to keep builds still.
  final Duration? task;
}

/// Foreman on sample data: kept in memory and gone when the app closes, with scripted personas and
/// builds that move by themselves. No model is called and nothing leaves the phone.
class SampleClient implements ForemanClient {
  SampleClient({this._pace = SamplePace.phone, this._now = DateTime.now})
    : _workspace = createSampleWorkspace(_now());

  static const _costPerTaskUsd = 0.02;
  static const _longestLog = 60;
  static const _openThreadAnswer = 'Yes, open a thread';
  static const _leaveItAnswer = 'No, leave it';
  static const _newProjectAnswer = 'A new project';

  final SamplePace _pace;
  final DateTime Function() _now;

  Workspace _workspace;
  final _followers = <void Function(Workspace)>[];

  /// One line of answers per conversation, so a slow thread never holds up another.
  final _queues = <String, Future<void>>{};

  /// Who is still to ask their question, per thread.
  final _stillToAsk = <String, List<Persona>>{};

  /// What closing and archiving took away, as it was, by its id.
  final _closed = <String, Work>{};
  final _archivedWorks = <String, List<Work>>{};

  /// An idea that waits for a yes or a project's name, per conversation.
  final _waitingIdeas = <String, String>{};

  /// The idea behind each proposed project, by its message.
  final _ideas = <String, String>{};
  Timer? _ticking;
  int _lastId = 0;

  // Commands

  @override
  void Function() follow(
    void Function(Workspace) onUpdate, {
    void Function(Trouble?)? onTrouble,
  }) {
    _followers.add(onUpdate);
    onUpdate(_workspace);
    if (_pace.task case final task?) {
      _ticking ??= Timer.periodic(task, (_) => _tick());
    }
    return () {
      _followers.remove(onUpdate);
      if (_followers.isNotEmpty) return;
      _ticking?.cancel();
      _ticking = null;
    };
  }

  @override
  Future<TeamGuide> readTeamGuide() async => sampleTeamGuide;

  /// Nothing fails in the sample.
  @override
  Future<void> tryAgain(String conversationId) async {}

  /// The sample always has every message.
  @override
  Future<void> loadOlder(String conversationId) async {}

  @override
  Future<void> sendMessage(String conversationId, String text) async {
    // Didi's own message shows at once, even while a persona is writing.
    final Conversation(:messages, :typing) = _conversationOf(conversationId);
    _updateConversation(
      conversationId,
      Conversation([...messages, DidiMessage(_newId(), text)], typing: typing),
    );
    _enqueue(
      conversationId,
      () => conversationId == mainChat
          ? _hearInMainChat(text)
          : _hearInThread(conversationId, text),
    );
  }

  @override
  Future<void> buildPlan(String workId, int planVersion) async {
    final work = _workOf(workId);
    if (work.stage != WorkStage.ready) {
      throw const Problem('The plan is not ready to build');
    }
    if (work.planVersion != planVersion) {
      throw const Problem('The plan has changed');
    }
    _startBuild(work);
    _enqueue(
      workId,
      () => _speak(
        workId,
        Persona.foreman,
        'On it. The card stays up to date, so you can leave this and come back.',
      ),
    );
  }

  @override
  Future<void> startAnyway(String workId) async {
    final work = _workOf(workId);
    if (work.waitsOn.isEmpty) throw const Problem('It waits for nothing');
    _startBuild(work);
  }

  /// The sample's works ask for design picks and plans only.
  @override
  Future<void> answerRequest(String requestId, Answer answer) async =>
      throw const Problem('The sample has no such request.');

  @override
  Future<void> closePlan(
    String workId,
    CloseMark mark, {
    String reason = '',
  }) async {
    final work = _workOf(workId);
    if (!work.canClose) throw const Problem('This plan is not open.');
    _closed[workId] = work;
    _updateWork(
      workId,
      (work) => work.copyWith(
        need: () => null,
        canClose: false,
        closed: Closed(mark, on: _workspace.today, reason: reason),
      ),
    );
    switch (mark) {
      case CloseMark.alreadyDone:
        _startFreed(work);
      case CloseMark.wontDo:
        _markBlocker(work, ended: true);
    }
  }

  @override
  Future<void> reopenPlan(String workId) async {
    final before = _closed.remove(workId);
    if (before == null) return;
    _updateWork(workId, (_) => before);
    _markBlocker(before, ended: false);
  }

  @override
  Future<void> archiveProject(
    String projectId, {
    required bool archived,
  }) async {
    final Workspace(:projects, archived: before, :works, :today) = _workspace;
    bool isIt(Project project) => project.id == projectId;
    final moving = (archived ? projects : before).where(isIt).firstOrNull;
    if (moving == null) return;
    final project = moving.copyWith(archivedOn: () => archived ? today : null);
    if (archived) {
      _archivedWorks[projectId] = [
        for (final work in works)
          if (work.projectId == projectId) work,
      ];
    }
    _update(
      _workspace.copyWith(
        projects: [
          ...projects.where((project) => !isIt(project)),
          if (!archived) project,
        ],
        archived: [
          ...before.where((project) => !isIt(project)),
          if (archived) project,
        ],
        works: archived
            ? [
                for (final work in works)
                  if (work.projectId != projectId) work,
              ]
            : [...works, ...?_archivedWorks.remove(projectId)],
      ),
    );
  }

  @override
  Future<void> pickDesign(String workId, String option) async {
    final need = _workOf(workId).need;
    if (need is! DesignPick || !need.options.contains(option)) {
      throw const Problem('There is no such design to pick');
    }
    _updateWork(
      workId,
      (work) => work.copyWith(
        need: () => null,
        settled: [
          ...work.settled,
          Settled(Persona.designer, 'Design: $option'),
        ],
      ),
    );
    _advance(_workOf(workId));
    _enqueue(
      workId,
      () => _speak(
        workId,
        Persona.designer,
        '"$option" it is. Handing it to the Developer.',
      ),
    );
  }

  @override
  Future<void> changeSettings(SettingsChange change) async {
    final now = _workspace.settings;
    _update(
      _workspace.copyWith(
        settings: OverallSettings(
          paused: change.paused ?? now.paused,
          stuckAfterMinutes: change.stuckAfterMinutes ?? now.stuckAfterMinutes,
          failedTries: change.failedTries ?? now.failedTries,
          dailySpendUsd: change.dailySpendUsd ?? now.dailySpendUsd,
          docsSites: now.docsSites,
        ),
      ),
    );
  }

  @override
  Future<void> useModel(TestedJob job, String model) async {
    final team = _workspace.team!;
    final ModelTests(:weeks, :inUse, :choices) = team.modelTests!;
    _update(
      _workspace.copyWith(
        team: Team(
          reviews: team.reviews,
          runs: team.runs,
          modelTests: ModelTests(
            weeks: weeks,
            inUse: {...inUse, job: model},
            choices: choices,
          ),
        ),
      ),
    );
  }

  @override
  Future<void> pauseProject(String projectId, {required bool paused}) async {
    final others = _workspace.pausedProjectIds.where((id) => id != projectId);
    _update(
      _workspace.copyWith(pausedProjectIds: {...others, if (paused) projectId}),
    );
  }

  @override
  Future<void> forgetMemory(String projectId) async {
    _update(
      _workspace.copyWith(
        projects: [
          for (final project in _workspace.projects)
            project.id == projectId
                ? project.copyWith(memory: () => null)
                : project,
        ],
      ),
    );
  }

  // The state

  String _newId() => 'm${++_lastId}';

  void _update(Workspace workspace) {
    _workspace = workspace;
    for (final onUpdate in [..._followers]) {
      onUpdate(workspace);
    }
  }

  Work _workOf(String id) => _workspace.works.firstWhere(
    (work) => work.id == id,
    orElse: () => throw const Problem('There is no such work'),
  );

  void _updateWork(String id, Work Function(Work) change) => _update(
    _workspace.copyWith(
      works: [
        for (final work in _workspace.works)
          work.id == id ? change(work) : work,
      ],
    ),
  );

  Conversation _conversationOf(String id) =>
      _workspace.conversations[id] ??
      (throw const Problem('There is no such chat'));

  void _updateConversation(String id, Conversation conversation) => _update(
    _workspace.copyWith(
      conversations: {..._workspace.conversations, id: conversation},
    ),
  );

  void _addMessage(String id, Message message) => _updateConversation(
    id,
    Conversation([..._conversationOf(id).messages, message]),
  );

  void _addCard(String id, ChatCard card) =>
      _addMessage(id, PersonaMessage(_newId(), Persona.foreman, card: card));

  Future<void> _speak(
    String id,
    Persona persona,
    String text, {
    Choices? choices,
    String? workId,
  }) async {
    _updateConversation(
      id,
      Conversation(_conversationOf(id).messages, typing: persona),
    );
    await Future<void>.delayed(_pace.typing);
    _addMessage(
      id,
      PersonaMessage(
        _newId(),
        persona,
        text: text,
        choices: choices,
        card: workId == null ? null : WorkCardRef(workId),
      ),
    );
  }

  void _enqueue(String id, Future<void> Function() task) {
    final before = _queues[id] ?? Future<void>.value();
    _queues[id] = before.then((_) => task()).catchError((Object error) {
      developer.log('The sample conversation stopped', error: error);
    });
  }

  void _closeChoices(String id) {
    final Conversation(:messages, :typing) = _conversationOf(id);
    _updateConversation(
      id,
      Conversation([
        for (final message in messages)
          if (message case PersonaMessage(:final choices?))
            PersonaMessage(
              message.id,
              message.persona,
              text: message.text,
              choices: choices.close(),
              card: message.card,
            )
          else
            message,
      ], typing: typing),
    );
  }

  void _record(String text, Map<String, String> details) {
    final event = LogEvent(
      id: _newId(),
      at: _now(),
      area: LogArea.system,
      level: LogLevel.ok,
      text: text,
      details: details,
    );
    final log = [event, ..._workspace.log].take(_longestLog).toList();
    _update(_workspace.copyWith(log: log));
  }

  // Planning, in a thread

  void _joinThread(String workId, Persona persona) {
    if (_workOf(workId).team.contains(persona)) return;
    _updateWork(workId, (work) => work.copyWith(team: [...work.team, persona]));
    _addMessage(
      workId,
      JoinedMessage(_newId(), persona, joinReasons[persona]!),
    );
  }

  Future<void> _askNext(String workId) async {
    final persona = _stillToAsk[workId]?.firstOrNull;
    if (persona == null) {
      _updateWork(
        workId,
        (work) => work.copyWith(
          stage: WorkStage.ready,
          need: () => const PlanApproval(),
        ),
      );
      return _speak(
        workId,
        Persona.foreman,
        'I think we have it. Here is what we settled on.',
        workId: workId,
      );
    }
    _joinThread(workId, persona);
    final question = questions[persona]!;
    await _speak(
      workId,
      persona,
      question.text,
      choices: Choices(
        question.options,
        sketched: question.sketched,
        recommended: 0,
      ),
    );
    _updateWork(
      workId,
      (work) => work.copyWith(need: () => Question(persona, question.text)),
    );
  }

  Future<void> _takeAnswer(
    String workId,
    Persona persona,
    String answer,
  ) async {
    _closeChoices(workId);
    _settle(workId, persona, questions[persona]!.settles(answer));
    _updateWork(workId, (work) => work.copyWith(need: () => null));
    _stillToAsk[workId] = _stillToAsk[workId]!.sublist(1);
    await _askNext(workId);
  }

  void _settle(String workId, Persona persona, String text) => _updateWork(
    workId,
    (work) => work.copyWith(
      settled: [...work.settled, Settled(persona, text)],
      planVersion: work.planVersion + 1,
    ),
  );

  Future<void> _openThread(String idea, String projectId) async {
    final id = 'work-${_newId()}';
    final team = teamFor(idea);
    _stillToAsk[id] = team;
    final work = Work(
      id: id,
      projectId: projectId,
      title: titleFrom(idea),
      stage: WorkStage.planning,
      planVersion: 1,
      team: const [],
      settled: const [],
      steps: const [],
      need: null,
      canClose: true,
    );
    _update(
      _workspace.copyWith(
        works: [work, ..._workspace.works],
        conversations: {
          ..._workspace.conversations,
          id: Conversation([DidiMessage(_newId(), idea)]),
        },
      ),
    );
    _enqueue(id, () => _askNext(id));
    await _speak(
      mainChat,
      Persona.foreman,
      'I opened a thread for that under $projectId. ${listNames(team)} will plan it with you '
      'there. Keep going here if something else is on your mind.',
      workId: id,
    );
  }

  // Answers

  /// Answers a question about everything, and says whether it was one.
  Future<bool> _answerStanding(String id, String text) async {
    final reply = standingReply(_workspace, text);
    if (reply == null) return false;
    await _speak(id, Persona.foreman, reply.text);
    for (final card in reply.cards) {
      _addCard(id, card);
    }
    return true;
  }

  static final _greeting = RegExp(
    r'^(hi|hey|hello|thanks|thank you)\b',
    caseSensitive: false,
  );

  Future<void> _hearInMainChat(String text) async {
    if (await _answerStanding(mainChat, text)) return;
    final named = _workspace.projects
        .where(
          (project) => text.toLowerCase().contains(project.name.toLowerCase()),
        )
        .firstOrNull;
    final waitingIdea = _waitingIdeas.remove(mainChat);
    _closeChoices(mainChat);
    if (named != null) return _openThread(waitingIdea ?? text, named.id);
    if (waitingIdea != null && text == _newProjectAnswer) {
      return _propose(waitingIdea);
    }
    if (_greeting.hasMatch(text) && text.length < 20) {
      return _speak(
        mainChat,
        Persona.foreman,
        'Hi. Tell me what you want to build, or ask how things are going.',
      );
    }
    _waitingIdeas[mainChat] = text;
    return _speak(
      mainChat,
      Persona.foreman,
      'I like it. Which project is it for?',
      choices: Choices([
        for (final project in _workspace.projects) project.name,
        _newProjectAnswer,
      ]),
    );
  }

  // New projects

  Future<void> _propose(String idea) async {
    await _speak(
      mainChat,
      Persona.product,
      'That needs a project of its own. Here is what I would set up. Is the name right?',
    );
    final id = _newId();
    _ideas[id] = idea;
    _addMessage(
      mainChat,
      PersonaMessage(id, Persona.product, card: projectFor(idea)),
    );
  }

  @override
  Future<void> createProject(String messageId) async {
    final idea = _ideas.remove(messageId);
    if (idea == null) throw const Problem('There is no such project');
    _makeProject(messageId, partsDone: 0);
    unawaited(_finishProject(messageId, idea));
  }

  // The sample holds no drawings.

  @override
  Future<String> readDrawing(String conversationId, String messageId) async =>
      throw const Problem('There is no such drawing');

  @override
  Future<void> pickDrawing(
    String conversationId,
    String messageId,
    List<int> choices,
  ) async => throw const Problem('There is no such drawing');

  Future<void> _finishProject(String messageId, String idea) async {
    for (var done = 1; done <= projectParts.length; done++) {
      await Future<void>.delayed(_pace.typing * 3);
      final made = _makeProject(messageId, partsDone: done);
      if (done != recordedAfter) continue;
      final project = projectFrom(made);
      _update(_workspace.copyWith(projects: [..._workspace.projects, project]));
      _enqueue(mainChat, () => _openThread(idea, project.id));
    }
  }

  NewProject _makeProject(String messageId, {required int partsDone}) {
    final Conversation(:messages, :typing) = _conversationOf(mainChat);
    final card = messages.firstWhere((message) => message.id == messageId);
    final made = withPartsDone(
      (card as PersonaMessage).card! as NewProject,
      partsDone,
    );
    _updateConversation(
      mainChat,
      Conversation([
        for (final message in messages)
          message == card
              ? PersonaMessage(messageId, card.persona, card: made)
              : message,
      ], typing: typing),
    );
    return made;
  }

  Future<void> _hearInThread(String workId, String text) async {
    if (await _answerStanding(workId, text)) return;
    final work = _workOf(workId);
    if (work.stage == WorkStage.building || work.stage == WorkStage.done) {
      return _hearAfterPlanning(work, text);
    }
    if (_stillToAsk[workId]?.firstOrNull case final asking?) {
      if (!text.endsWith('?')) return _takeAnswer(workId, asking, text);
      final ScriptedQuestion(:options, :reason) = questions[asking]!;
      return _speak(
        workId,
        asking,
        'I would go with "${options.first}". $reason',
      );
    }
    final listener = listenerFor(text);
    _joinThread(workId, listener);
    _settle(workId, listener, text);
    return _speak(
      workId,
      listener,
      'Makes sense. I added that to the plan.',
      workId: workId,
    );
  }

  Future<void> _hearAfterPlanning(Work work, String text) async {
    final idea = _waitingIdeas[work.id];
    if (idea != null && (text == _openThreadAnswer || text == _leaveItAnswer)) {
      _closeChoices(work.id);
      _waitingIdeas.remove(work.id);
      if (text == _leaveItAnswer) {
        return _speak(work.id, Persona.foreman, 'All right, I left it.');
      }
      _enqueue(mainChat, () => _openThread(idea, work.projectId));
      return _speak(
        work.id,
        Persona.foreman,
        'Opened. You will find it in the main chat.',
      );
    }
    if (text.endsWith('?')) {
      if (work.need case DesignPick(:final options)) {
        return _speak(
          work.id,
          Persona.designer,
          'I would go with "${options.first}". It is easier to read on a small phone. It is '
          'your call, though.',
        );
      }
      final status = statusOf(work, paused: isPaused(_workspace, work));
      return _speak(
        work.id,
        status.persona,
        '${status.phase}. Right now: ${status.text}.',
      );
    }
    _waitingIdeas[work.id] = text;
    final reason = work.stage == WorkStage.done
        ? 'This one is finished.'
        : 'This build has started, so I will not change it halfway.';
    return _speak(
      work.id,
      Persona.foreman,
      '$reason Shall I open a new thread for that?',
      choices: const Choices([
        _openThreadAnswer,
        _leaveItAnswer,
      ], recommended: 0),
    );
  }

  // Builds

  void _startBuild(Work work) {
    final planned = stepsFor(team: work.team, settled: work.settled);
    _updateWork(
      work.id,
      (work) => work.copyWith(
        stage: WorkStage.building,
        need: () => null,
        steps: atTask(planned, planned.first.tasks.length),
        waitsOn: const [],
      ),
    );
  }

  /// Starts the plans that waited for [done] alone.
  void _startFreed(Work done) {
    for (final work in heldUpBy(_workspace, done)) {
      final left = [
        for (final blocker in work.waitsOn)
          if (blocker.workId != done.id) blocker,
      ];
      if (left.isEmpty) {
        _startBuild(work);
      } else {
        _updateWork(work.id, (work) => work.copyWith(waitsOn: left));
      }
    }
  }

  /// Tells the plans that wait for [blocker] whether it can still be done.
  void _markBlocker(Work blocker, {required bool ended}) {
    for (final work in heldUpBy(_workspace, blocker)) {
      final waitsOn = [
        for (final Blocker(:workId, :title, ended: before) in work.waitsOn)
          Blocker(
            workId: workId,
            title: title,
            ended: workId == blocker.id ? ended : before,
          ),
      ];
      final stopped = [
        for (final Blocker(:title, :ended) in waitsOn)
          if (ended) title,
      ];
      _updateWork(
        work.id,
        (work) => work.copyWith(
          waitsOn: waitsOn,
          need: () => stopped.isEmpty ? null : StoppedBlocker(stopped),
        ),
      );
    }
  }

  void _tick() {
    for (final work in beingBuilt(_workspace)) {
      if (!isPaused(_workspace, work)) _advance(work);
    }
  }

  void _advance(Work work) {
    final step = work.steps
        .where(
          (step) => step.tasks.any((task) => task.state == TaskState.active),
        )
        .firstOrNull;
    if (step == null) return;
    final finished = step.tasks.firstWhere(
      (task) => task.state == TaskState.active,
    );
    final doneTasks =
        1 +
        work.steps
            .expand((step) => step.tasks)
            .where((task) => task.state == TaskState.done)
            .length;
    final steps = atTask(work.steps, doneTasks);

    _record('${finished.text}: done', {
      'item': work.title,
      'step': step.title,
      'by': step.persona.displayName,
    });
    final cost = CostEntry(
      day: _workspace.today,
      projectId: work.projectId,
      persona: step.persona,
      usd: _costPerTaskUsd,
    );
    _update(_workspace.copyWith(costs: [..._workspace.costs, cost]));

    if (doneTasks == taskCount(steps)) {
      _updateWork(
        work.id,
        (work) =>
            work.copyWith(steps: steps, stage: WorkStage.done, canClose: false),
      );
      _startFreed(work);
      _enqueue(
        mainChat,
        () => _speak(
          mainChat,
          Persona.foreman,
          '"${work.title}" is done and on staging.',
          workId: work.id,
        ),
      );
      return;
    }
    final design = steps[designStep];
    final waitsForPick =
        design.persona == Persona.designer &&
        design.tasks.last.state == TaskState.active;
    if (!waitsForPick) {
      _updateWork(work.id, (work) => work.copyWith(steps: steps));
      return;
    }
    _updateWork(
      work.id,
      (work) => work.copyWith(
        steps: steps,
        need: () =>
            const DesignPick(['Keep it on this screen', 'Give it more room']),
      ),
    );
    _enqueue(
      work.id,
      () => _speak(
        work.id,
        Persona.designer,
        'Two versions are ready. Which one should we build?',
        workId: work.id,
      ),
    );
  }
}
