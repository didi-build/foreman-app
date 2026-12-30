import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';

// What the personas say on sample data. Foreman's planning takes this file's place.

class ScriptedQuestion {
  const ScriptedQuestion({
    required this.text,
    required this.options,
    required this.reason,
    required this._settledAs,
    this.sketched = false,
  });

  final String text;
  final List<String> options;

  /// Why the persona would pick the first option.
  final String reason;
  final bool sketched;
  final String _settledAs;

  String settles(String answer) =>
      '$_settledAs: ${answer.substring(0, 1).toLowerCase()}${answer.substring(1)}';
}

/// What each planner asks. Foreman asks nothing.
const questions = {
  Persona.product: ScriptedQuestion(
    text: 'How big should the first version be?',
    options: ['The smallest slice I can try', 'The whole thing at once'],
    reason: 'You find out sooner whether it helps, and the rest can follow.',
    settledAs: 'First version',
  ),
  Persona.designer: ScriptedQuestion(
    text: 'Which of these two feels right?',
    options: ['Right where you are', 'On its own screen'],
    reason: 'It is one tap less, and you keep your place.',
    sketched: true,
    settledAs: 'Placement',
  ),
  Persona.developer: ScriptedQuestion(
    text: 'What should happen when there is no signal?',
    options: ['Keep it and send it later', 'Say it did not work'],
    reason: 'Nothing you typed gets lost.',
    settledAs: 'No signal',
  ),
  Persona.quality: ScriptedQuestion(
    text: 'What would bother you most if it broke?',
    options: ['Losing what someone typed', 'Showing something out of date'],
    reason: 'It cannot be undone, so I would test it hardest.',
    settledAs: 'Tests hardest for',
  ),
};

const joinReasons = {
  Persona.product: 'joined to shape the idea',
  Persona.designer: 'joined to look at the screen',
  Persona.developer: 'joined to work out how to build it',
  Persona.quality: 'joined to check what could go wrong',
};

RegExp _words(String words) => RegExp('\\b($words)\\b', caseSensitive: false);

final _topics = {
  Persona.designer: _words(
    'show|screen|look|design|page|button|theme|colou?r|layout|view|dark',
  ),
  Persona.quality: _words(
    'edit|delete|undo|bug|break|wrong|safe|change|lose|losing',
  ),
  Persona.developer: _words(
    'send|sync|save|offline|signal|fast|slow|email|notify|export|import',
  ),
};

Iterable<Persona> _touchedBy(String text) =>
    _topics.keys.where((persona) => _topics[persona]!.hasMatch(text));

/// Product always leads. Up to two others join when the idea touches their work.
List<Persona> teamFor(String idea) {
  final others = _touchedBy(idea).take(2);
  return [
    Persona.product,
    ...others.isEmpty ? const [Persona.designer] : others,
  ];
}

/// Who picks up a note that is not an answer to a question.
Persona listenerFor(String note) =>
    _touchedBy(note).firstOrNull ?? Persona.product;

const _longestTitle = 52;

/// The idea's first sentence, cut at a word when long.
String titleFrom(String idea) {
  final first = idea
      .split(RegExp(r'[.!?]\s|\n'))
      .first
      .replaceFirst(RegExp(r'[.!?]$'), '');
  if (first.isEmpty) return first;
  final title = first.substring(0, 1).toUpperCase() + first.substring(1);
  if (title.length <= _longestTitle) return title;
  final cut = title
      .substring(0, _longestTitle - 2)
      .replaceFirst(RegExp(r'\s+\S*$'), '');
  return '$cut…';
}

Step _step(String title, Persona persona, Map<String, String> notesByTask) =>
    Step(
      title: title,
      persona: persona,
      tasks: [
        for (final MapEntry(key: text, value: note) in notesByTask.entries)
          Task(text, TaskState.todo, note: note),
      ],
    );

/// The six steps of a build. A note appears once its task starts.
List<Step> stepsFor({
  required List<Persona> team,
  required List<Settled> settled,
}) => [
  _step('Plan settled', Persona.product, {
    'Talk it through with you': settled.isEmpty
        ? 'Keeping it to what you asked for.'
        : '${settled.first.text}. That sets the size of everything else.',
    'You tap Build it': 'You settled it, so I am not adding anything on top.',
  }),
  _step('Split into 2 items', Persona.product, {
    'Read the plan': 'Looking for the part that is useful by itself.',
    'Look at the code it touches':
        'The saving part and the screen do not depend on each other.',
    'Write two small items':
        'Two items, so the first can ship even if the second needs a change.',
  }),
  if (team.contains(Persona.designer))
    _step('Design the screen', Persona.designer, {
      'Draw two versions':
          'One keeps your place, the other gives it more room.',
      'Check both on a phone, light and dark': 'The second one gets tight at large text sizes, so I gave it a second line.',
      'You pick one': 'Both work. This one is about taste, so it is yours.',
    })
  else
    _step('Check the screens', Persona.developer, {
      'Look for anything that changes on screen':
          'No new screen here, so there is nothing to draw first.',
    }),
  _step('Build it', Persona.developer, {
    'Write the tests first':
        'Starting with the case that would hurt most if it broke.',
    'Make the change':
        'There is already a save helper here, so I am reusing it.',
    'Open the pull request': 'Small enough to read in one go.',
  }),
  _step('Review it', Persona.quality, {
    'Read the change': 'It matches the plan. Now I want to see it working.',
    'Use it in a real browser':
        'Tapping twice quickly, going back, and turning the signal off.',
    'Try to break it': 'Nothing was lost in any of those, so it passes.',
  }),
  _step('Put it on staging', Persona.foreman, {
    'Merge it': 'Every check is green on the last commit.',
    'Open the staging page and check it':
        'The page answers and shows the new version.',
  }),
];

/// Which step the design is, when a build has one.
const designStep = 2;

/// [steps] with the first [doneTasks] tasks done and the next one active.
List<Step> atTask(List<Step> steps, int doneTasks) {
  var index = 0;
  TaskState next() {
    final place = index++;
    if (place < doneTasks) return TaskState.done;
    return place == doneTasks ? TaskState.active : TaskState.todo;
  }

  return [
    for (final step in steps)
      Step(
        title: step.title,
        persona: step.persona,
        tasks: [
          for (final task in step.tasks)
            Task(task.text, next(), note: task.note),
        ],
      ),
  ];
}

int taskCount(List<Step> steps) =>
    steps.fold(0, (count, step) => count + step.tasks.length);

const projectParts = [
  'Database',
  'Code repository',
  'Web address',
  'First version of the site',
];

/// Foreman knows a project once its repository is there.
const recordedAfter = 2;

const _nameWords = 3;

NewProject projectFor(String idea) {
  final words = RegExp('[a-z0-9]+')
      .allMatches(idea.toLowerCase())
      .map((match) => match[0]!)
      .take(_nameWords);
  return NewProject(
    name: [
      for (final word in words)
        word.substring(0, 1).toUpperCase() + word.substring(1),
    ].join(' '),
    purpose: titleFrom(idea),
    address: '${words.join('-')}.didi.build',
    holdsPersonalData: true,
    storesFiles: false,
  );
}

NewProject withPartsDone(NewProject project, int done) => NewProject(
  name: project.name,
  purpose: project.purpose,
  address: project.address,
  holdsPersonalData: project.holdsPersonalData,
  storesFiles: project.storesFiles,
  state: done == projectParts.length
      ? NewProjectState.made
      : NewProjectState.making,
  parts: [
    for (final (index, title) in projectParts.indexed)
      ProjectPart(title, done: index < done),
  ],
);

Project projectFrom(NewProject made) {
  final id = made.address.split('.').first;
  return Project(
    id: id,
    name: id,
    repository: 'didi-build/$id',
    holdsPersonalData: made.holdsPersonalData,
    packageRegistries: const ['npm'],
    hosting: 'Cloudflare',
    hasFileStorage: made.storesFiles,
    canArchive: true,
  );
}
