// Seam: the rules about work, costs, suggestions and standing answers (unit): plain values in,
// plain values out. The cases are those of test/workspace.test.ts and test/live-client.test.tsx.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/sample/sample_data.dart';
import 'package:foreman_app/workspace/sample/script.dart';
import 'package:foreman_app/workspace/standing_answers.dart';
import 'package:foreman_app/workspace/suggestions.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';

void main() {
  final workspace = createSampleWorkspace(DateTime.utc(2026, 6, 17, 9, 41));
  final [designPick, building, ...] = workspace.works;

  Work real({
    WorkStage stage = WorkStage.building,
    bool? working,
    Need? need,
    List<Step> steps = const [],
    List<Blocker> waitsOn = const [],
    String id = 'real',
    int planVersion = 1,
  }) => Work(
    id: id,
    projectId: 'launchpad',
    title: 'A piece of work',
    stage: stage,
    planVersion: planVersion,
    team: const [Persona.product],
    settled: const [],
    steps: steps,
    need: need,
    working: working,
    waitsOn: waitsOn,
  );
  Work planning(Need? need, {String id = 'planning', int planVersion = 1}) =>
      real(
        id: id,
        stage: need is PlanApproval ? WorkStage.ready : WorkStage.planning,
        need: need,
        planVersion: planVersion,
      );
  Workspace withWorks(List<Work> works) => Workspace(
    today: workspace.today,
    projects: workspace.projects,
    works: works,
    conversations: workspace.conversations,
    settings: workspace.settings,
    pausedProjectIds: const {},
    costs: const [],
    reports: const [],
    log: const [],
  );
  const openRequests = OpenRequests([
    Request(id: 'r1', persona: Persona.quality, question: 'May I merge it?'),
  ], answerPage: 'https://example.com/answer');

  group('a plan that waits for other work', () {
    Blocker blocker(String title, {bool ended = false}) =>
        Blocker(workId: title.toLowerCase(), title: title, ended: ended);
    Work waiting(List<String> titles, {WorkStage stage = WorkStage.building}) =>
        real(
          id: 'waiting',
          stage: stage,
          working: false,
          waitsOn: titles.map(blocker).toList(),
        );

    test('says what it waits for, and is not the next step of anyone', () {
      final work = waiting(['Tags']);
      final status = statusOf(work, paused: true);
      expect(status.text, 'Waits for Tags');
      expect(status.phase, 'Blocked');
      expect(status.progress, isNull);
      expect(turnOf(work, paused: true), Turn.otherWork);
      expect(
        statusOf(waiting(['A', 'B', 'C']), paused: false).text,
        'Waits for A and 2 more',
      );
    });

    test('is held up only once Didi has approved it', () {
      final tags = real(id: 'tags');
      final other = real(id: 'other');
      final blocked = waiting(['Tags']);
      final works = withWorks([tags, other, blocked]);
      expect(heldUpBy(works, tags), [blocked]);
      expect(heldUpBy(works, other), isEmpty);
      final planned = waiting(['Tags'], stage: WorkStage.ready);
      expect(isBlocked(planned), isFalse);
      expect(heldUpBy(withWorks([tags, planned]), tags), isEmpty);
    });

    test('needs Didi when that work was stopped', () {
      final work = real(
        need: const StoppedBlocker(['Tags']),
        waitsOn: [blocker('Tags', ended: true)],
      );
      expect(
        statusOf(work, paused: false).text,
        'Not started. Tags was stopped',
      );
      expect(turnOf(work, paused: false), Turn.didi);
      expect(personasWaiting(work), [Persona.foreman]);
    });

    test('is counted apart from what is being built', () {
      final reply = standingReply(
        withWorks([
          waiting(['Tags']),
        ]),
        'What is running?',
      )!;
      expect(
        reply.text,
        'Nothing is building right now. One plan waits for other work.',
      );
      expect(reply.cards, hasLength(1));
    });
  });

  group('what a piece of work says about itself', () {
    test('names the step, the task and who is on it', () {
      final status = statusOf(building, paused: false);
      expect(status.text, 'Make the change');
      expect(status.persona, Persona.developer);
      expect(status.active, isTrue);
      expect(status.phase, 'Step 4 of 6');
      expect(status.progress, 9 / 16);
    });

    test('is not active while it waits for Didi or is paused', () {
      final picking = statusOf(designPick, paused: false);
      expect(picking.text, 'Two designs, you pick one');
      expect(picking.active, isFalse);
      final paused = statusOf(building, paused: true);
      expect(paused.text, 'Paused');
      expect(paused.active, isFalse);
    });

    test('says who asks and what', () {
      final work = planning(const Question(Persona.quality, 'What if?'));
      expect(statusOf(work, paused: false).text, 'Quality asks: What if?');
    });

    test('is paused by its own project or by the overall pause', () {
      expect(isPaused(workspace, building), isFalse);
      expect(
        isPaused(
          workspace.copyWith(pausedProjectIds: {building.projectId}),
          building,
        ),
        isTrue,
      );
      const settings = OverallSettings(
        paused: true,
        stuckAfterMinutes: null,
        failedTries: null,
        dailySpendUsd: null,
        docsSites: 0,
      );
      expect(
        isPaused(workspace.copyWith(settings: settings), building),
        isTrue,
      );
    });

    for (final (name, work, text, active) in [
      (
        'planned by nobody right now',
        real(stage: WorkStage.planning, working: false),
        'Waiting for the team',
        false,
      ),
      (
        'looked at by the team',
        real(stage: WorkStage.planning, working: true),
        'The team is looking at it',
        false,
      ),
      (
        'waiting for an answer while it is planned',
        real(stage: WorkStage.planning, working: false, need: openRequests),
        'Waiting for you',
        false,
      ),
      (
        'not split into steps yet',
        real(working: true),
        'Splitting it into steps',
        true,
      ),
      (
        'waiting for an answer while it is built',
        real(working: false, need: openRequests, steps: building.steps),
        'Waiting for you',
        false,
      ),
      (
        'between two steps',
        real(working: false, steps: building.steps),
        'Waiting. Next: Make the change',
        false,
      ),
      (
        'past its last task',
        real(working: true, steps: atTask(building.steps, 99)),
        'Finishing up',
        true,
      ),
    ]) {
      test('says what happens when it is $name', () {
        final status = statusOf(work, paused: false);
        expect(status.text, text);
        expect(status.active, active);
      });
    }
  });

  group('the suggestions', () {
    List<String> labels(Workspace of, [String id = mainChat]) => [
      for (final suggestion in suggestionsFor(of, id)) suggestion.label,
    ];

    test('puts what moves work soonest first, then the three questions', () {
      final question = planning(const Question(Persona.product, 'Which?'));
      final approval = planning(const PlanApproval(), id: 'ready');
      expect(labels(withWorks([question, approval, designPick])).take(5), [
        'Pick a design',
        'Review the plan',
        ...standingQuestions,
      ]);
    });

    test('shows each next step once, however many works wait for it', () {
      Work asking(String id) => planning(
        const OpenRequests([], answerPage: 'https://windmill.example'),
        id: id,
      );
      final approval = planning(const PlanApproval(), id: 'ready');
      final of = withWorks([asking('newer'), asking('older'), approval]);
      expect(labels(of).take(3), [
        'Answer a request',
        'Review the plan',
        standingQuestions.first,
      ]);
      expect(
        suggestionsFor(of, mainChat).first,
        isA<OpenSuggestion>().having((it) => it.workId, 'workId', 'newer'),
      );
    });

    test('names what a pill opens, for a screen reader', () {
      expect(
        suggestionsFor(withWorks([designPick]), mainChat).first.accessibleLabel,
        'Pick a design: Add a How it works section',
      );
    });

    test('always offers the three questions, in every conversation', () {
      expect(labels(withWorks([])), containsAll(standingQuestions));
      for (final work in workspace.works) {
        expect(labels(workspace, work.id), containsAll(standingQuestions));
      }
    });

    test('offers to build the plan version Didi sees', () {
      final ready = planning(const PlanApproval(), planVersion: 4);
      expect(
        suggestionsFor(withWorks([ready]), ready.id).first,
        isA<BuildSuggestion>().having((it) => it.planVersion, 'planVersion', 4),
      );
    });
  });

  group('the answers that need no model', () {
    test('say what needs Didi, with a card for each', () {
      final reply = standingReply(workspace, 'What needs me?')!;
      expect(reply.text, 'One thing needs you.');
      expect((reply.cards.single as WorkCardRef).workId, designPick.id);
      expect(
        standingReply(withWorks([]), 'What needs me?')!.text,
        'Nothing needs you right now.',
      );
    });

    test('count what is running apart from what waits for its next step', () {
      final works = [
        real(id: 'a', working: true),
        real(id: 'b', working: true),
        real(id: 'c', working: false),
      ];
      final reply = standingReply(withWorks(works), 'What is running?')!;
      expect(
        reply.text,
        '2 builds are moving along. One build waits for its next step.',
      );
      expect(reply.cards, hasLength(3));
    });

    test('leave every other message to the personas', () {
      expect(standingReply(workspace, 'Add a search page'), isNull);
      expect(standingReply(workspace, 'What is the plan?'), isNull);
    });
  });

  group('the costs', () {
    test('sum to the same total by day, project and persona', () {
      final Workspace(:costs, :projects, :today) = workspace;
      final total = totalCost(costs);
      for (final sums in [
        costBy(
          costs,
          (entry) => entry.day,
          weekEnding(today),
        ).map((it) => it.usd),
        costBy(
          costs,
          (entry) => entry.projectId,
          projects.map((project) => project.id),
        ).map((it) => it.usd),
        costBy(
          costs,
          (entry) => entry.persona,
          Persona.values,
        ).map((it) => it.usd),
      ]) {
        expect(sums.reduce((a, b) => a + b), closeTo(total, 0.0001));
      }
    });

    test('names today, and other days by weekday', () {
      expect(weekEnding('2026-03-02').first, '2026-02-24');
      expect(dayLabel('2026-06-17', '2026-06-17'), 'Today');
      expect(dayLabel('2026-06-15', '2026-06-17'), 'Mon');
    });

    test('shows dollars and cents', () {
      expect(formatUsd(0.4), r'$0.40');
      expect(formatUsd(25), r'$25.00');
    });
  });

  group('the script', () {
    test('titles an idea with its first sentence, cut at a word when long', () {
      expect(
        titleFrom('add a dark theme. It follows the phone.'),
        'Add a dark theme',
      );
      final long = titleFrom('word ' * 40);
      expect(long.length, lessThanOrEqualTo(52));
      expect(long, endsWith('word…'));
    });

    test('brings in the personas an idea needs, with Product first', () {
      expect(teamFor('Fix the delete bug on the settings screen'), [
        Persona.product,
        Persona.designer,
        Persona.quality,
      ]);
      expect(teamFor('Do something'), [Persona.product, Persona.designer]);
    });

    test('has exactly one active task until everything is done', () {
      final steps = stepsFor(
        team: const [Persona.product, Persona.designer],
        settled: const [],
      );
      int active(int done) => atTask(steps, done)
          .expand((step) => step.tasks)
          .where((task) => task.state == TaskState.active)
          .length;
      expect(active(0), 1);
      expect(active(5), 1);
      expect(active(taskCount(steps)), 0);
    });
  });

  test('names people as in a sentence', () {
    expect(listNames([Persona.product]), 'Product');
    expect(
      listNames([Persona.product, Persona.designer]),
      'Product and Designer',
    );
    expect(
      listNames([Persona.product, Persona.designer, Persona.quality]),
      'Product, Designer and Quality',
    );
  });

  test('uses no Flutter, so the rules run anywhere (ADR 0009)', () {
    final imports = Directory('lib/workspace')
        .listSync(recursive: true)
        .whereType<File>()
        .expand((file) => file.readAsLinesSync())
        .where((line) => line.startsWith('import '));
    expect(imports, isNotEmpty);
    for (final line in imports) {
      expect(line, isNot(contains('package:flutter')));
      expect(line, isNot(contains('material_ui')));
      expect(line, isNot(contains('dart:ui')));
    }
  });
}
