import 'package:foreman_app/workspace/types.dart';

// The pills above the message box: the likeliest next steps first, then the three questions that
// are always there (Didi's pick, 2026-12-22), then an idea to start from.

sealed class Suggestion {
  const Suggestion(this.label);

  final String label;

  /// What a screen reader says.
  String get accessibleLabel => label;
}

/// Sends its label as Didi's message.
class SaySuggestion extends Suggestion {
  const SaySuggestion(super.label);
}

/// Opens a work's thread.
class OpenSuggestion extends Suggestion {
  const OpenSuggestion(super.label, this.workId, this.title);

  final String workId;
  final String title;

  @override
  String get accessibleLabel => '$label: $title';
}

class BuildSuggestion extends Suggestion {
  const BuildSuggestion(super.label, this.workId, this.planVersion);

  final String workId;
  final int planVersion;
}

const standingQuestions = [
  'What needs me?',
  'What is running?',
  'What did it cost?',
];

const _firstIdea = 'Let people edit a form answer after sending it';
const _mostNextSteps = 2;

/// What moves work soonest comes first.
int _urgency(Need need) => switch (need) {
  DesignPick() => 0,
  OpenRequests() || StoppedBlocker() => 1,
  PlanApproval() => 2,
  Question() => 3,
};

String _openLabel(Need need) => switch (need) {
  DesignPick() => 'Pick a design',
  OpenRequests() => 'Answer a request',
  PlanApproval() => 'Review the plan',
  StoppedBlocker() => 'Unblock a plan',
  Question(:final persona) => 'Answer ${persona.displayName}',
};

Iterable<Suggestion> _forMainChat(Workspace workspace) {
  // By urgency, and in the workspace's own order within one. Two pills that read the same tell
  // Didi nothing, so each label shows once; "What needs me?" lists the rest.
  final byLabel = <String, OpenSuggestion>{};
  for (var urgency = 0; urgency <= 3; urgency++) {
    for (final work in workspace.works) {
      if (work.need case final need? when _urgency(need) == urgency) {
        final label = _openLabel(need);
        byLabel.putIfAbsent(
          label,
          () => OpenSuggestion(label, work.id, work.title),
        );
      }
    }
  }
  return byLabel.values.take(_mostNextSteps);
}

List<Suggestion> _forThread(Work work) => switch (work.need) {
  Question() => const [SaySuggestion('What would you pick?')],
  PlanApproval() => [BuildSuggestion('Build it', work.id, work.planVersion)],
  DesignPick() ||
  OpenRequests() => const [SaySuggestion('Which one do you recommend?')],
  StoppedBlocker() => const [],
  null when work.stage == WorkStage.building => const [
    SaySuggestion('How far along is this?'),
  ],
  null => const [],
};

List<Suggestion> suggestionsFor(Workspace workspace, String conversationId) {
  final standing = standingQuestions.map(SaySuggestion.new);
  final inMainChat = conversationId == mainChat;
  if (inMainChat) {
    return [
      ..._forMainChat(workspace),
      ...standing,
      const SaySuggestion(_firstIdea),
    ];
  }
  final thread = workspace.conversations[conversationId];
  if (thread != null && !thread.takesMessages) return const [];
  return [
    for (final work in workspace.works)
      if (work.id == conversationId) ..._forThread(work),
    ...standing,
  ];
}
