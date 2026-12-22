import 'package:foreman_app/workspace/personas.dart';

// Everything the app shows, in the shapes the screens read. Nothing here changes in place: a new
// state is a new object, so a screen can compare what it has with what arrived.

class Project {
  const Project({
    required this.id,
    required this.name,
    required this.hosting,
    required this.packageRegistries,
    required this.hasFileStorage,
    this.holdsPersonalData,
    this.memory,
  });

  final String id;
  final String name;
  final String hosting;
  final List<String> packageRegistries;
  final bool hasFileStorage;

  /// Null when Foreman does not say.
  final bool? holdsPersonalData;

  /// Short notes the team keeps from past chats, or null when there are none.
  final String? memory;

  Project withoutMemory() => Project(
    id: id,
    name: name,
    hosting: hosting,
    packageRegistries: packageRegistries,
    hasFileStorage: hasFileStorage,
    holdsPersonalData: holdsPersonalData,
  );
}

enum TaskState { todo, active, done }

class Task {
  const Task(this.text, this.state, {this.note});

  final String text;
  final TaskState state;

  /// What the persona wrote down when it started or finished this.
  final String? note;
}

class Step {
  const Step({required this.title, required this.persona, required this.tasks});

  final String title;
  final Persona persona;
  final List<Task> tasks;
}

enum WorkStage {
  /// Being talked through.
  planning,

  /// Didi can tap "Build it".
  ready,
  building,
  done,
}

class Request {
  const Request({required this.id, required this.persona, required this.text});

  final String id;
  final Persona persona;
  final String text;
}

/// Something only Didi can answer.
sealed class Need {
  const Need();
}

class DesignPick extends Need {
  const DesignPick(this.options);

  final List<String> options;
}

/// Open requests that Didi answers outside the app for now.
class OpenRequests extends Need {
  const OpenRequests(this.requests, {required this.answerPage});

  final List<Request> requests;
  final String answerPage;
}

class PlanApproval extends Need {
  const PlanApproval();
}

class Question extends Need {
  const Question(this.persona, this.text);

  final Persona persona;
  final String text;
}

class Settled {
  const Settled(this.persona, this.text);

  final Persona persona;
  final String text;
}

/// One idea, from the first message to staging. Its id is also its thread's id.
class Work {
  const Work({
    required this.id,
    required this.projectId,
    required this.title,
    required this.stage,
    required this.planVersion,
    required this.team,
    required this.settled,
    required this.steps,
    required this.need,
    this.working,
  });

  final String id;
  final String projectId;
  final String title;
  final WorkStage stage;

  /// Goes up each time the plan changes, so an approval names the plan Didi saw.
  final int planVersion;

  /// The personas who joined, in order.
  final List<Persona> team;
  final List<Settled> settled;

  /// Empty until it is built.
  final List<Step> steps;
  final Need? need;

  /// Whether someone is on it right now, for real work. The sample leaves it out, since there a
  /// stage alone says so.
  final bool? working;

  /// This work with some of it changed. Pass [need] as a function, so it can become null.
  Work copyWith({
    WorkStage? stage,
    int? planVersion,
    List<Persona>? team,
    List<Settled>? settled,
    List<Step>? steps,
    Need? Function()? need,
  }) => Work(
    id: id,
    projectId: projectId,
    title: title,
    stage: stage ?? this.stage,
    planVersion: planVersion ?? this.planVersion,
    team: team ?? this.team,
    settled: settled ?? this.settled,
    steps: steps ?? this.steps,
    need: need == null ? this.need : need(),
    working: working,
  );
}

class Choices {
  const Choices(
    this.options, {
    this.recommended,
    this.sketched = false,
    this.answered = false,
  });

  final List<String> options;

  /// The index of the option the persona would pick.
  final int? recommended;

  /// Shows a small sketch above each option.
  final bool sketched;
  final bool answered;

  Choices close() => Choices(
    options,
    recommended: recommended,
    sketched: sketched,
    answered: true,
  );
}

sealed class ChatCard {
  const ChatCard();
}

class WorkCardRef extends ChatCard {
  const WorkCardRef(this.workId);

  final String workId;
}

class CostCardRef extends ChatCard {
  const CostCardRef();
}

sealed class Message {
  const Message(this.id);

  final String id;
}

class DidiMessage extends Message {
  const DidiMessage(super.id, this.text);

  final String text;
}

class PersonaMessage extends Message {
  const PersonaMessage(
    super.id,
    this.persona, {
    this.text,
    this.choices,
    this.card,
  });

  final Persona persona;
  final String? text;
  final Choices? choices;
  final ChatCard? card;
}

class JoinedMessage extends Message {
  const JoinedMessage(super.id, this.persona, this.reason);

  final Persona persona;
  final String reason;
}

class Conversation {
  const Conversation(this.messages, {this.typing});

  final List<Message> messages;

  /// Who is writing right now.
  final Persona? typing;
}

class OverallSettings {
  const OverallSettings({
    required this.paused,
    required this.stuckAfterMinutes,
    required this.failedTries,
    required this.dailySpendUsd,
    required this.docsSites,
  });

  final bool paused;

  /// Null when it is not set, as are the two below.
  final int? stuckAfterMinutes;
  final int? failedTries;
  final num? dailySpendUsd;
  final int docsSites;
}

class CostEntry {
  const CostEntry({
    required this.day,
    required this.projectId,
    required this.persona,
    required this.usd,
  });

  /// The day it was spent, as YYYY-MM-DD.
  final String day;

  /// Null for the main chat, which belongs to no project.
  final String? projectId;
  final Persona persona;
  final double usd;
}

class DailyReport {
  const DailyReport({
    required this.day,
    required this.movedForward,
    required this.waitingForDidi,
    required this.spentUsd,
    required this.scan,
  });

  final String day;
  final int movedForward;
  final int waitingForDidi;
  final double spentUsd;
  final String scan;
}

enum LogArea { run, github, system }

enum LogLevel { ok, warning, error }

class LogEvent {
  const LogEvent({
    required this.id,
    required this.at,
    required this.area,
    required this.level,
    required this.text,
    required this.details,
  });

  final String id;
  final DateTime at;
  final LogArea area;
  final LogLevel level;
  final String text;

  /// Technical facts by name, copied as they are for debugging. Never a secret.
  final Map<String, String> details;
}

/// The main chat's id. Every other conversation is a thread with its work's id.
const mainChat = 'main';

class Workspace {
  const Workspace({
    required this.readOnly,
    required this.today,
    required this.projects,
    required this.works,
    required this.conversations,
    required this.settings,
    required this.pausedProjectIds,
    required this.costs,
    required this.reports,
    required this.log,
  });

  /// Real work that can be seen and not changed here yet: no messages, no "Build it" and no
  /// settings.
  final bool readOnly;

  /// Today, as YYYY-MM-DD, by the server's clock.
  final String today;
  final List<Project> projects;

  /// Newest first.
  final List<Work> works;
  final Map<String, Conversation> conversations;
  final OverallSettings settings;

  /// The projects whose own pause is on.
  final Set<String> pausedProjectIds;

  /// The last seven days.
  final List<CostEntry> costs;

  /// Newest first.
  final List<DailyReport> reports;

  /// Newest first.
  final List<LogEvent> log;

  Workspace copyWith({
    List<Project>? projects,
    List<Work>? works,
    Map<String, Conversation>? conversations,
    OverallSettings? settings,
    Set<String>? pausedProjectIds,
    List<CostEntry>? costs,
    List<LogEvent>? log,
  }) => Workspace(
    readOnly: readOnly,
    today: today,
    projects: projects ?? this.projects,
    works: works ?? this.works,
    conversations: conversations ?? this.conversations,
    settings: settings ?? this.settings,
    pausedProjectIds: pausedProjectIds ?? this.pausedProjectIds,
    costs: costs ?? this.costs,
    reports: reports,
    log: log ?? this.log,
  );
}
