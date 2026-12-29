import 'package:foreman_app/workspace/personas.dart';

/// Who is on the team, what each member is told, and how a plan gets built (Foreman's ADR 0137).
class TeamGuide {
  const TeamGuide({
    required this.members,
    required this.path,
    required this.stuck,
  });

  final List<TeamMember> members;

  /// From the idea to staging, in order.
  final List<PathStep> path;

  /// What happens when work cannot go on.
  final ({List<Persona> personas, String title, String text}) stuck;
}

class TeamMember {
  const TeamMember(
    this.persona, {
    required this.role,
    required this.does,
    required this.instructions,
    this.caresMostAbout = const [],
    this.never = const [],
    this.limits,
  });

  final Persona persona;

  /// In one line.
  final String role;
  final List<String> does;

  /// Most important first.
  final List<String> caresMostAbout;
  final List<String> never;

  /// How long and for how much they may work each time they start.
  final ({int minutes, num usd})? limits;
  final List<Instructions> instructions;
}

/// What the model gets as this member, word for word.
class Instructions {
  const Instructions({required this.when, required this.text});

  final String when;
  final String text;
}

class PathStep {
  const PathStep(
    this.persona, {
    required this.title,
    required this.detail,
    this.others = const [],
    this.onlyWhen,
    this.handover,
  });

  /// Whose step it is. Null for Didi's own.
  final Persona? persona;
  final List<Persona> others;
  final String title;
  final String detail;

  /// Why a plan may skip it.
  final String? onlyWhen;
  final ({String startsWith, String handsOver, String goesWrong})? handover;
}

/// The steps in order, with those that are skipped for the same reason together.
List<({String? onlyWhen, List<PathStep> steps})> pathParts(
  List<PathStep> path,
) {
  final parts = <({String? onlyWhen, List<PathStep> steps})>[];
  for (final step in path) {
    if (parts.isEmpty || parts.last.onlyWhen != step.onlyWhen) {
      parts.add((onlyWhen: step.onlyWhen, steps: []));
    }
    parts.last.steps.add(step);
  }
  return parts;
}
