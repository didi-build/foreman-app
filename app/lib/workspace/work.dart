import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';

// What a piece of work says about itself: pure answers the screens and the clients share.

class WorkStatus {
  const WorkStatus({
    required this.text,
    required this.persona,
    required this.phase,
    this.active = false,
    this.progress,
  });

  /// One line: what is happening now, or what it waits for.
  final String text;

  /// Whose face goes beside it.
  final Persona persona;

  /// "Step 3 of 6", "Planning" or "Done".
  final String phase;

  /// Someone is working on it at this moment.
  final bool active;

  /// 0 to 1, or null when it is not being built.
  final double? progress;
}

TaskState stepState(Step step) {
  if (step.tasks.every((task) => task.state == TaskState.done)) {
    return TaskState.done;
  }
  return step.tasks.every((task) => task.state == TaskState.todo)
      ? TaskState.todo
      : TaskState.active;
}

bool isPaused(Workspace workspace, Work work) =>
    workspace.settings.paused ||
    workspace.pausedProjectIds.contains(work.projectId);

double _progressOf(Work work) {
  final tasks = [for (final step in work.steps) ...step.tasks];
  if (tasks.isEmpty) return 0;
  return tasks.where((task) => task.state == TaskState.done).length /
      tasks.length;
}

/// What a build waits for from Didi, or null when it waits for nothing.
String? _waitingText(Need? need) => switch (need) {
  null => null,
  DesignPick() => 'Two designs, you pick one',
  _ => 'Waiting for you',
};

String _several(List<String> titles) => titles.length < 3
    ? titles.join(' and ')
    : '${titles.first} and ${titles.length - 1} more';

const _takingAnswer = 'Foreman has your answer';

WorkStatus _buildStatus(Work work, bool paused) {
  if (work.need case StoppedBlocker(:final titles)) {
    return WorkStatus(
      text: 'Not started. ${_several(titles)} was stopped',
      persona: Persona.foreman,
      phase: 'Blocked',
    );
  }
  if (isBlocked(work)) {
    return WorkStatus(
      text:
          'Waits for ${_several([for (final blocker in work.waitsOn) blocker.title])}',
      persona: Persona.foreman,
      phase: 'Blocked',
    );
  }
  final idle = work.working == false;
  final waiting = _waitingText(work.need);
  final active = waiting == null && !paused && !idle;
  if (work.steps.isEmpty) {
    return WorkStatus(
      text:
          waiting ??
          (work.hasNewAnswer ? _takingAnswer : 'Splitting it into steps'),
      persona: Persona.product,
      active: active,
      phase: 'Building',
      progress: 0,
    );
  }
  final index = work.steps.indexWhere(
    (step) => stepState(step) != TaskState.done,
  );
  final step = index < 0 ? null : work.steps[index];
  final task = step?.tasks.firstWhere((task) => task.state != TaskState.done);
  final now = task?.text ?? 'Finishing up';
  return WorkStatus(
    text:
        waiting ??
        (paused
            ? 'Paused'
            : work.hasNewAnswer
            ? _takingAnswer
            : idle
            ? 'Waiting. Next: $now'
            : now),
    persona: step?.persona ?? Persona.foreman,
    active: active,
    phase: step == null
        ? 'Building'
        : 'Step ${index + 1} of ${work.steps.length}',
    progress: _progressOf(work),
  );
}

String _planningText(Work work) => switch (work) {
  Work(need: OpenRequests()) => 'Waiting for you',
  Work(hasNewAnswer: true) => _takingAnswer,
  Work(working: null) => 'Talking it through',
  Work(working: true) => 'The team is looking at it',
  _ => 'Waiting for the team',
};

WorkStatus statusOf(Work work, {required bool paused}) => switch (work.stage) {
  WorkStage.planning => switch (work.need) {
    Question(:final persona, :final text) => WorkStatus(
      text: '${persona.displayName} asks: $text',
      persona: persona,
      phase: 'Planning',
    ),
    _ => WorkStatus(
      text: _planningText(work),
      persona: Persona.product,
      phase: 'Planning',
    ),
  },
  WorkStage.ready => const WorkStatus(
    text: 'The plan is ready for your OK',
    persona: Persona.foreman,
    phase: 'Planning',
  ),
  WorkStage.building => _buildStatus(work, paused),
  WorkStage.done => const WorkStatus(
    text: 'Done and on staging',
    persona: Persona.foreman,
    phase: 'Done',
  ),
};

/// Didi has approved it, and it starts by itself once other work is done.
bool isBlocked(Work work) =>
    work.isOpen &&
    work.stage == WorkStage.building &&
    work.waitsOn.isNotEmpty &&
    work.need == null;

/// When a blocked plan starts.
String startsOnceDone(Work work) => switch (work.waitsOn) {
  [Blocker(:final title)] => 'It starts by itself once $title is done.',
  _ => 'It starts by itself once all of these are done.',
};

/// The approved plans that cannot start before [work] is done.
List<Work> heldUpBy(Workspace workspace, Work work) => [
  for (final other in workspace.works)
    if (other.isOpen &&
        other.stage == WorkStage.building &&
        other.waitsOn.any((blocker) => blocker.workId == work.id))
      other,
];

/// Everyone who waits for Didi's answer on [work], each once.
List<Persona> personasWaiting(Work work) => switch (work.need) {
  null => const [],
  OpenRequests(:final requests) => {
    for (final request in requests) request.persona,
  }.toList(),
  Question(:final persona) => [persona],
  DesignPick() => const [Persona.designer],
  PlanApproval() || StoppedBlocker() => const [Persona.foreman],
};

/// One line under the title of [work]: what it waits for, or how far it is. That it holds up other
/// plans is worth knowing before Didi opens it.
String lineOf(Work work, WorkStatus status, {required int holdsUp}) {
  final line = switch (work.need) {
    OpenRequests(requests: [_]) => '1 answer needed',
    OpenRequests(:final requests) => '${requests.length} answers needed',
    null when status.active && status.progress != null => status.phase,
    _ => status.text,
  };
  return switch (holdsUp) {
    0 => line,
    1 => 'Holds up 1 plan. $line',
    _ => 'Holds up $holdsUp plans. $line',
  };
}

/// The works that wait for Didi, in one project or in all.
List<Work> needingDidi(Workspace workspace, [String? projectId]) => [
  for (final work in workspace.works)
    if (work.need != null && (projectId == null || work.projectId == projectId))
      work,
];

/// Everyone who waits for Didi, each once, in one project or in all.
List<Persona> everyoneWaiting(Workspace workspace, [String? projectId]) => {
  for (final work in needingDidi(workspace, projectId))
    ...personasWaiting(work),
}.toList();

/// Who moves an open piece of work next.
enum Turn { didi, team, otherWork, nobody }

Turn turnOf(Work work, {required bool paused}) {
  if (work.need != null) return Turn.didi;
  if (isBlocked(work)) return Turn.otherWork;
  if (paused && work.stage == WorkStage.building) return Turn.nobody;
  return work.working == false && !work.hasNewAnswer ? Turn.nobody : Turn.team;
}

/// The threads that are not done: what needs Didi first, each group in the workspace's own order.
List<Work> openThreads(Workspace workspace) {
  final open = workspace.works.where((work) => work.isOpen);
  return [
    ...open.where((work) => work.need != null),
    ...open.where((work) => work.need == null),
  ];
}

List<Work> beingBuilt(Workspace workspace) => [
  for (final work in _buildsNotWaitingForDidi(workspace))
    if (work.working != false) work,
];

/// Builds that nobody is on right now and that do not wait for Didi either.
List<Work> waitingForNextStep(Workspace workspace) => [
  for (final work in _buildsNotWaitingForDidi(workspace))
    if (work.working == false) work,
];

Iterable<Work> _buildsNotWaitingForDidi(Workspace workspace) =>
    workspace.works.where(
      (work) =>
          work.isOpen &&
          work.stage == WorkStage.building &&
          work.need == null &&
          !isBlocked(work),
    );

/// Approved plans that wait for other work.
List<Work> blockedBuilds(Workspace workspace) =>
    workspace.works.where(isBlocked).toList();

String projectName(Workspace workspace, String projectId) =>
    workspace.projects
        .followedBy(workspace.archived)
        .where((project) => project.id == projectId)
        .firstOrNull
        ?.name ??
    projectId;
