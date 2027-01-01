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
    this.repository,
    this.canArchive = false,
    this.archivedOn,
    this.health,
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

  /// Its repository on GitHub, as owner/name. Null from a service that does not say yet.
  final String? repository;

  /// False from a service that cannot do it yet.
  final bool canArchive;

  /// The day Didi archived it, as YYYY-MM-DD, or null.
  final String? archivedOn;

  /// What needs a look in its repository. Null until Foreman has looked once.
  final Health? health;

  /// This project with some of it changed. Pass functions, so a value can become null.
  Project copyWith({
    String? Function()? memory,
    String? Function()? archivedOn,
  }) => Project(
    id: id,
    name: name,
    hosting: hosting,
    packageRegistries: packageRegistries,
    hasFileStorage: hasFileStorage,
    holdsPersonalData: holdsPersonalData,
    memory: memory == null ? this.memory : memory(),
    repository: repository,
    canArchive: canArchive,
    archivedOn: archivedOn == null ? this.archivedOn : archivedOn(),
    health: health,
  );
}

/// What needs a look in a project's repository (Foreman's ADR 0140).
class Health {
  const Health({
    required this.mainPasses,
    required this.pullRequests,
    required this.securityHoles,
    required this.codeFindings,
  });

  /// Null while the checks run, or without any.
  final bool? mainPasses;

  /// Oldest first.
  final List<PullRequest> pullRequests;

  /// The serious ones. Null when GitHub does not look for them.
  final int? securityHoles;

  /// The serious ones. Null when there is no code scan.
  final int? codeFindings;
}

/// One that is open and belongs to no plan.
class PullRequest {
  const PullRequest({
    required this.number,
    required this.title,
    required this.isUpdate,
    required this.passes,
  });

  final int number;
  final String title;

  /// A version update that GitHub proposes by itself.
  final bool isUpdate;

  /// Null while its checks run, or without any.
  final bool? passes;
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

/// One way to answer a request, as Foreman offers it.
class AnswerOption {
  const AnswerOption({
    required this.label,
    required this.effect,
    required this.choice,
    required this.hint,
    this.options = const [],
    this.defaultWords,
  });

  final String label;

  /// What happens after it.
  final String effect;

  /// What Foreman calls this answer, sent back as it came.
  final String choice;
  final List<String> options;

  /// What the field for Didi's words asks.
  final String hint;

  /// What is sent when Didi writes nothing. Null when Didi has to write something.
  final String? defaultWords;

  /// The answer with [typed], or null while words are missing.
  Answer? answerWith(String typed) {
    final words = typed.trim().isEmpty ? defaultWords : typed;
    return words == null
        ? null
        : Answer(choice, options: options, words: words);
  }
}

/// What Didi answers to a request.
class Answer {
  const Answer(this.choice, {this.options = const [], this.words = ''});

  final String choice;
  final List<String> options;
  final String words;
}

class Request {
  const Request({
    required this.id,
    required this.persona,
    required this.question,
    this.why = '',
    this.suggestion,
    this.options = const [],
    this.readTitle = '',
    this.about = const [],
    this.link,
  });

  final String id;
  final Persona persona;
  final String question;

  /// Why it waits for Didi, in a line. Empty when Foreman does not say.
  final String why;

  /// What the team would do.
  final String? suggestion;

  /// Empty when Didi answers it outside the app.
  final List<AnswerOption> options;

  /// The title over [about], which stays folded.
  final String readTitle;
  final List<({String title, String text})> about;

  /// Where to look at the work itself.
  final ({String title, Uri page})? link;
}

/// Something only Didi can answer.
sealed class Need {
  const Need();
}

class DesignPick extends Need {
  const DesignPick(this.options);

  final List<String> options;
}

/// Open requests of Foreman's.
class OpenRequests extends Need {
  const OpenRequests(this.requests, {required this.answerPage});

  final List<Request> requests;

  /// Where Didi answers the ones that the app cannot take.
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

/// The work this one waited for will not be finished, so Didi says how to go on.
class StoppedBlocker extends Need {
  const StoppedBlocker(this.titles);

  final List<String> titles;
}

/// Another work that has to be done before this one starts.
class Blocker {
  const Blocker({
    required this.workId,
    required this.title,
    this.ended = false,
  });

  final String workId;
  final String title;

  /// It is over and was not finished.
  final bool ended;
}

class Settled {
  const Settled(this.persona, this.text);

  final Persona persona;
  final String text;
}

/// The plan the team wrote in a work's thread.
class WorkPlan {
  const WorkPlan({
    required this.hash,
    required this.plan,
    required this.productDirection,
  });

  /// Names exactly this plan.
  final String hash;
  final String plan;

  /// Why it is worth doing.
  final String productDirection;
}

enum CloseMark {
  wontDo("Won't do"),
  alreadyDone('Already done');

  const CloseMark(this.label);

  final String label;
}

/// How Didi closed a plan.
class Closed {
  const Closed(this.mark, {required this.on, this.reason = ''});

  final CloseMark mark;

  /// The day, as YYYY-MM-DD.
  final String on;
  final String reason;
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
    this.hasNewAnswer = false,
    this.working,
    this.plan,
    this.chatCostUsd,
    this.waitsOn = const [],
    this.closed,
    this.canClose = false,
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

  /// Didi has just answered a request of it, and Foreman is about to go on.
  final bool hasNewAnswer;

  /// Whether someone is on it right now, for real work. The sample leaves it out, since there a
  /// stage alone says so.
  final bool? working;

  /// Null until the team has written one.
  final WorkPlan? plan;

  /// What talking about it cost so far, or null when nobody counted.
  final double? chatCostUsd;

  /// What has to be done before it starts. Empty once it has started.
  final List<Blocker> waitsOn;

  /// Null unless Didi closed it. Then nothing new starts for it.
  final Closed? closed;
  final bool canClose;

  /// Not done, and not closed either.
  bool get isOpen => stage != WorkStage.done && closed == null;

  /// This work with some of it changed. Pass [need] as a function, so it can become null.
  Work copyWith({
    WorkStage? stage,
    int? planVersion,
    List<Persona>? team,
    List<Settled>? settled,
    List<Step>? steps,
    Need? Function()? need,
    List<Blocker>? waitsOn,
    Closed? closed,
    bool? canClose,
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
    hasNewAnswer: hasNewAnswer,
    working: working,
    plan: plan,
    chatCostUsd: chatCostUsd,
    waitsOn: waitsOn ?? this.waitsOn,
    closed: closed ?? this.closed,
    canClose: canClose ?? this.canClose,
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

/// `open` waits for Didi's tap. `replaced` has a newer card below it.
enum NewProjectState { open, replaced, making, stopped, made }

/// A project the team proposes, and what became of it (Foreman's ADR 0139).
class NewProject extends ChatCard {
  const NewProject({
    required this.name,
    required this.purpose,
    required this.address,
    required this.holdsPersonalData,
    required this.storesFiles,
    this.state = NewProjectState.open,
    this.parts = const [],
    this.problem = '',
    this.canTryAgain = false,
  });

  final String name;
  final String purpose;
  final String address;
  final bool holdsPersonalData;
  final bool storesFiles;
  final NewProjectState state;

  /// What it is made of. Empty until Didi's tap.
  final List<ProjectPart> parts;

  /// Why it stopped. Empty when it did not.
  final String problem;
  final bool canTryAgain;
}

class ProjectPart {
  const ProjectPart(this.title, {required this.done});

  final String title;
  final bool done;
}

/// A screen that Didi shapes by choosing for each of its parts (Foreman's ADR 0142).
class Drawing extends ChatCard {
  const Drawing({
    required this.title,
    required this.height,
    required this.parts,
    this.picked,
    this.isReplaced = false,
  });

  /// What every drawing is made for. Its [height] is measured at this width.
  static const double width = 375;

  final String title;
  final double height;
  final List<DrawingPart> parts;

  /// What Didi sent last, as an index for each part. Null before the first time.
  final List<int>? picked;

  /// Whether a newer drawing took its place.
  final bool isReplaced;
}

class DrawingPart {
  const DrawingPart(this.name, {required this.choices, this.first = 0});

  /// What is chosen here, such as "What is loudest".
  final String name;
  final List<String> choices;

  /// The index of the one it opens with.
  final int first;
}

sealed class Message {
  const Message(this.id);

  final String id;
}

class DidiMessage extends Message {
  const DidiMessage(super.id, this.text, {this.isOnItsWay = false});

  final String text;

  /// Shown already, and not taken by Foreman yet.
  final bool isOnItsWay;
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

enum AnswerFailure { unreachable, refused, noModel, unusable, tooLong }

/// The team could not answer. Only ever the last message, since asking again replaces it.
class FailedMessage extends Message {
  const FailedMessage(super.id, this.failure);

  final AnswerFailure failure;
}

class Conversation {
  const Conversation(
    this.messages, {
    this.typing,
    this.hasOlder = false,
    this.takesMessages = true,
  });

  final List<Message> messages;

  /// Whether there are messages before these, which the client's `loadOlder` brings.
  final bool hasOlder;

  /// False for work that was planned outside the chat.
  final bool takesMessages;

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

/// What one model used on one day.
class ModelUse {
  const ModelUse({
    required this.day,
    required this.model,
    required this.usd,
    required this.requests,
    required this.inputTokens,
    required this.cachedTokens,
    required this.outputTokens,
  });

  /// As YYYY-MM-DD.
  final String day;
  final String model;
  final double usd;
  final int requests;

  /// Everything read, [cachedTokens] included.
  final int inputTokens;
  final int cachedTokens;
  final int outputTokens;
}

/// What one project used of one model on one day.
class ProjectModelUse extends ModelUse {
  const ProjectModelUse({
    required this.projectId,
    required super.day,
    required super.model,
    required super.usd,
    required super.requests,
    required super.inputTokens,
    required super.cachedTokens,
    required super.outputTokens,
  });

  /// Null for the main chat, which belongs to no project.
  final String? projectId;
}

/// A cost that is the same every month.
class FixedBill {
  const FixedBill({
    required this.id,
    required this.name,
    required this.detail,
    required this.usdPerMonth,
  });

  final String id;
  final String name;

  /// What it pays for, in a few words.
  final String detail;
  final double usdPerMonth;
}

/// The [FixedBill.id] of the bill that the servers are on.
const digitalOcean = 'digitalocean';

/// What the models used and what the rest costs, for the graphs.
class Usage {
  const Usage({
    required this.models,
    this.bills = const [],
    this.billedThrough,
    this.servers = const [],
    this.byProject = const [],
    this.hostingBill,
    this.serverUse = const {},
  });

  /// The last thirty days.
  final List<ModelUse> models;

  /// Empty from a service that does not send them yet.
  final List<FixedBill> bills;

  /// The last day whose DeepInfra numbers are its bill's, as YYYY-MM-DD. Null while all of them are
  /// Foreman's own count.
  final String? billedThrough;

  /// What DigitalOcean's bill pays for. Empty from a service that does not send them yet.
  final List<Server> servers;

  /// The agents' and the chat's part of [models], by project. Always Foreman's own count, because
  /// the bill names no project. Empty from a service that does not send it yet.
  final List<ProjectModelUse> byProject;

  /// DigitalOcean's own bill, or null while it was not read.
  final HostingBill? hostingBill;

  /// How busy each server was over the last days, oldest first, by [Server.id].
  final Map<String, List<ServerStep>> serverUse;
}

/// DigitalOcean's bill of one month.
class HostingBill {
  const HostingBill({
    required this.month,
    required this.usd,
    required this.taxUsd,
    required this.billedThrough,
  });

  /// As YYYY-MM.
  final String month;

  /// Tax included.
  final double usd;
  final double taxUsd;

  /// What the amount covers: up to this moment, or the month's end.
  final DateTime billedThrough;

  bool get isWholeMonth =>
      billedThrough.toUtc().month != int.parse(month.substring(5));
}

/// How busy a server was in three hours.
class ServerStep {
  const ServerStep({
    required this.at,
    required this.memoryGb,
    required this.idle,
  });

  /// When it starts.
  final DateTime at;

  /// The most memory in use.
  final double memoryGb;

  /// The share of the time the processor had nothing to do, from 0 to 1.
  final double idle;
}

/// One of the computers Foreman runs on.
class Server {
  const Server({
    required this.id,
    required this.name,
    required this.detail,
    required this.cpus,
    required this.memoryGb,
    required this.diskGb,
    required this.region,
    required this.usdPerMonth,
    required this.runs,
  });

  final String id;
  final String name;

  /// What it is for, in one sentence.
  final String detail;

  /// Processor cores.
  final int cpus;
  final int memoryGb;
  final int diskGb;
  final String region;
  final double usdPerMonth;
  final List<ServerPart> runs;
}

/// One thing that runs on a server.
class ServerPart {
  const ServerPart({required this.name, required this.detail});

  final String name;

  /// What it does, in a few words.
  final String detail;
}

/// One week's reviews by Quality.
class WeekReviews {
  const WeekReviews({
    required this.week,
    required this.passed,
    required this.sentBack,
  });

  /// Its Sunday, as YYYY-MM-DD.
  final String week;
  final int passed;
  final int sentBack;
}

/// The ended runs of one persona on one model.
class PersonaRuns {
  const PersonaRuns({
    required this.persona,
    required this.model,
    required this.finished,
    required this.ended,
    required this.usd,
  });

  final Persona persona;
  final String model;

  /// Of [ended], those that ended with a result.
  final int finished;
  final int ended;
  final double usd;
}

/// What the weekly test tests a model on, and who does that job.
enum TestedJob {
  reviews('Checking work', Persona.quality),
  plans('Splitting plans', Persona.product),
  decisions('Deciding together', Persona.team),
  chat('Answering in the chat', Persona.foreman),
  code('Writing code', Persona.developer),
  servers('Working on servers', Persona.platform),
  designs('Designing', Persona.designer);

  const TestedJob(this.title, this.persona);

  final String title;
  final Persona persona;
}

/// How one model did at one job in one week's test.
class ModelTestResult {
  const ModelTestResult({
    required this.job,
    required this.model,
    required this.correct,
    required this.total,
    required this.usd,
    this.isBaseline = false,
  });

  final TestedJob job;
  final String model;
  final int correct;
  final int total;
  final double usd;

  /// Claude, which is tested once a month to compare with.
  final bool isBaseline;
}

/// One week's test. It has no results when the test failed.
class TestWeek {
  const TestWeek({required this.week, required this.results});

  /// Its Sunday, as YYYY-MM-DD.
  final String week;
  final List<ModelTestResult> results;
}

/// The weekly model tests, and the model each job uses now.
class ModelTests {
  const ModelTests({
    required this.weeks,
    required this.inUse,
    this.choices = const {},
  });

  /// Oldest first.
  final List<TestWeek> weeks;
  final Map<TestedJob, String> inUse;

  /// The models that Didi may give each job.
  final Map<TestedJob, Set<String>> choices;

  bool canUse(String model, TestedJob job) =>
      choices[job]?.contains(model) ?? false;
}

/// How well the team works, over the last twelve weeks.
class Team {
  const Team({required this.reviews, required this.runs, this.modelTests});

  /// Oldest first.
  final List<WeekReviews> reviews;
  final List<PersonaRuns> runs;

  /// Null from a service that does not send them yet.
  final ModelTests? modelTests;
}

class DailyReport {
  const DailyReport({
    required this.day,
    required this.movedForward,
    required this.waitingForDidi,
    this.blockingForDidi,
    this.longestWait,
    required this.spentUsd,
    required this.scan,
  });

  final String day;
  final int movedForward;
  final int waitingForDidi;

  /// How many of those hold work up. Null in older reports, as is [longestWait].
  final int? blockingForDidi;
  final Duration? longestWait;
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
    required this.today,
    required this.projects,
    required this.works,
    required this.conversations,
    required this.settings,
    required this.pausedProjectIds,
    required this.costs,
    required this.reports,
    required this.log,
    this.archived = const [],
    this.usage,
    this.team,
  });

  /// Today, as YYYY-MM-DD, by the server's clock.
  final String today;
  final List<Project> projects;

  /// The projects Didi archived. Their works are not here, and their past costs are.
  final List<Project> archived;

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

  /// Null from a service that does not send it yet.
  final Usage? usage;

  /// Null from a service that does not send it yet.
  final Team? team;

  /// The projects to name when showing [costs]: also an archived one, while it still has some.
  List<Project> get projectsWithCosts => [
    ...projects,
    for (final project in archived)
      if (costs.any((entry) => entry.projectId == project.id)) project,
  ];

  /// The projects that used a model lately, archived ones included.
  List<Project> get projectsWithUse => [
    for (final project in [...projects, ...archived])
      if (usage?.byProject.any((use) => use.projectId == project.id) ?? false)
        project,
  ];

  Workspace copyWith({
    List<Project>? projects,
    List<Project>? archived,
    List<Work>? works,
    Map<String, Conversation>? conversations,
    OverallSettings? settings,
    Set<String>? pausedProjectIds,
    List<CostEntry>? costs,
    List<LogEvent>? log,
    Team? team,
  }) => Workspace(
    today: today,
    projects: projects ?? this.projects,
    archived: archived ?? this.archived,
    works: works ?? this.works,
    conversations: conversations ?? this.conversations,
    settings: settings ?? this.settings,
    pausedProjectIds: pausedProjectIds ?? this.pausedProjectIds,
    costs: costs ?? this.costs,
    reports: reports,
    log: log ?? this.log,
    usage: usage,
    team: team ?? this.team,
  );
}
