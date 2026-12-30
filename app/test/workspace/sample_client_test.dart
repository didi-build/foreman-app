// Seam: the sample client behind the ForemanClient interface (unit): what Foreman's real service
// must also do, such as threads that never wait for each other and an approval that names one plan
// version. Time is simulated, so nothing really waits.
import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/sample/sample_client.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';

const _typing = Duration(seconds: 1);

class _Started {
  _Started(this.time, {Duration? task})
    : client = SampleClient(
        pace: SamplePace(typing: _typing, task: task),
      ) {
    stop = client.follow((workspace) => now = workspace);
  }

  final FakeAsync time;
  final SampleClient client;
  late final void Function() stop;
  late Workspace now;

  Work titled(String title) =>
      now.works.firstWhere((work) => work.title == title);

  List<Message> messages([String id = mainChat]) =>
      now.conversations[id]!.messages;

  void send(String text, {String to = mainChat}) {
    unawaited(client.sendMessage(to, text));
    time.elapse(_typing * 3);
  }

  /// Runs a command to its end and gives back why it was refused, or null.
  String? refusal(Future<void> Function() command) {
    String? reason;
    unawaited(
      command().then<void>(
        (_) {},
        onError: (Object error) => reason = (error as Problem).message,
      ),
    );
    time.flushMicrotasks();
    return reason;
  }

  Work planToReady(String idea) {
    send('$idea in form-trial');
    final id = titled('$idea in form-trial').id;
    Work work() => now.works.firstWhere((work) => work.id == id);
    while (work().stage == WorkStage.planning) {
      expect(work().need, isA<Question>());
      final settled = work().settled.length;
      send('The small one', to: id);
      expect(work().settled, hasLength(settled + 1));
    }
    return work();
  }
}

void main() {
  void withClient(
    String name,
    void Function(_Started) body, {
    Duration? task,
  }) => test(name, () {
    fakeAsync((time) {
      final started = _Started(time, task: task);
      body(started);
      started.stop();
    });
  });

  withClient('shows Didi\'s message at once, before any answer', (started) {
    unawaited(started.client.sendMessage(mainChat, 'Hello'));
    expect((started.messages().last as DidiMessage).text, 'Hello');
    started.time.elapse(_typing);
    expect(started.messages().last, isA<PersonaMessage>());
  });

  withClient('plans two ideas side by side, each in its own thread', (started) {
    unawaited(
      started.client.sendMessage(mainChat, 'Add a search page to form-trial'),
    );
    started.send('Send a weekly email from foreman-app');
    final planning = started.now.works.where(
      (work) => work.stage == WorkStage.planning,
    );
    expect(planning.map((work) => work.need), [
      isA<Question>(),
      isA<Question>(),
    ]);
  });

  withClient('asks which project an idea is for when it cannot tell', (
    started,
  ) {
    started.send('Add a search box');
    expect((started.messages().last as PersonaMessage).choices!.options, [
      'foreman-app',
      'form-trial',
      'launchpad',
      'A new project',
    ]);
    started.send('launchpad');
    expect(started.now.works.first.title, 'Add a search box');
    expect(started.now.works.first.projectId, 'launchpad');
    final asked = started.messages().whereType<PersonaMessage>().firstWhere(
      (message) => message.choices != null,
    );
    expect(asked.choices!.answered, isTrue);
  });

  withClient('makes a new project from one tap, and plans its idea there', (
    started,
  ) {
    started
      ..send('Garden notes for my club')
      ..send('A new project');
    final PersonaMessage(:id, :card) =
        started.messages().last as PersonaMessage;
    expect((card! as NewProject).address, 'garden-notes-for.didi.build');
    expect(started.refusal(() => started.client.createProject(id)), null);
    started.time.elapse(_typing * 20);
    final made = started.messages().whereType<PersonaMessage>().firstWhere(
      (message) => message.id == id,
    );
    expect((made.card! as NewProject).state, NewProjectState.made);
    expect(started.now.projects.last.name, 'garden-notes-for');
    expect(started.now.works.first.projectId, 'garden-notes-for');
    expect(
      started.refusal(() => started.client.createProject(id)),
      'There is no such project',
    );
  });

  withClient('refuses to build a plan that changed after Didi saw it', (
    started,
  ) {
    final ready = started.planToReady('Add a search page');
    started.send('Also search old answers', to: ready.id);
    final changed = started.titled(ready.title);
    expect(changed.planVersion, greaterThan(ready.planVersion));
    final client = started.client;
    expect(
      started.refusal(() => client.buildPlan(ready.id, ready.planVersion)),
      'The plan has changed',
    );
    expect(
      started.refusal(() => client.buildPlan(ready.id, changed.planVersion)),
      isNull,
    );
    expect(started.titled(ready.title).stage, WorkStage.building);
  });

  withClient('starts a build once, however often it is tapped', (started) {
    final ready = started.planToReady('Add a search page');
    Future<void> build() =>
        started.client.buildPlan(ready.id, ready.planVersion);
    expect(started.refusal(build), isNull);
    expect(started.refusal(build), 'The plan is not ready to build');
  });

  withClient('starts a plan by itself once the work it waits for is done', (
    started,
  ) {
    expect(isBlocked(started.titled('Theme switch in the header')), isTrue);
    while (started.titled('Dark theme').stage != WorkStage.done) {
      started.time.elapse(_typing);
    }
    final freed = started.titled('Theme switch in the header');
    expect(freed.waitsOn, isEmpty);
    expect(freed.steps, isNotEmpty);
    expect(
      started.refusal(() => started.client.startAnyway(freed.id)),
      'It waits for nothing',
    );
  }, task: _typing);

  withClient('holds a build at the design pick, then takes it to Done', (
    started,
  ) {
    final ready = started.planToReady('Add a search page');
    final spent = started.now.costs.length;
    unawaited(started.client.buildPlan(ready.id, ready.planVersion));
    started.time.elapse(const Duration(minutes: 10));
    expect(started.titled(ready.title).need, isA<DesignPick>());

    expect(
      started.refusal(() => started.client.pickDesign(ready.id, 'A third one')),
      'There is no such design to pick',
    );
    unawaited(started.client.pickDesign(ready.id, 'Give it more room'));
    started.time.elapse(const Duration(minutes: 10));
    expect(started.titled(ready.title).stage, WorkStage.done);
    expect(started.now.costs.length, greaterThan(spent));
  }, task: const Duration(seconds: 10));

  withClient('moves nothing in a paused project while the others go on', (
    started,
  ) {
    unawaited(started.client.pauseProject('launchpad', paused: true));
    final before = started.titled('Dark theme');
    expect(before.projectId, 'launchpad');
    started.time.elapse(const Duration(minutes: 10));
    expect(started.titled('Weekly cost summary').stage, WorkStage.done);
    expect(started.titled('Dark theme').steps, same(before.steps));

    unawaited(started.client.pauseProject('launchpad', paused: false));
    started.time.elapse(const Duration(minutes: 10));
    expect(started.titled('Dark theme').stage, WorkStage.done);
  }, task: const Duration(seconds: 10));

  withClient(
    'does not change a build that has started, and offers a new thread instead',
    (started) {
      final Work(:id, :settled) = started.titled('Weekly cost summary');
      started.send('Add a chart to it', to: id);
      expect((started.messages(id).last as PersonaMessage).choices!.options, [
        'Yes, open a thread',
        'No, leave it',
      ]);
      expect(started.titled('Weekly cost summary').settled, same(settled));
      started.send('Yes, open a thread', to: id);
      expect(started.titled('Add a chart to it').projectId, 'foreman-app');
    },
  );

  withClient('changes only the settings it is given', (started) {
    unawaited(
      started.client.changeSettings(const SettingsChange(failedTries: 5)),
    );
    expect(started.now.settings.failedTries, 5);
    expect(started.now.settings.stuckAfterMinutes, 60);
    expect(started.now.settings.paused, isFalse);
  });

  withClient('forgets what the team remembers about one project', (started) {
    unawaited(started.client.forgetMemory('form-trial'));
    expect(started.now.projects.map((project) => project.memory), [
      isNotNull,
      isNull,
      isNull,
    ]);
  });
}
