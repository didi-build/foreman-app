import 'package:foreman_app/design/work_card.dart';
import 'package:foreman_app/design/work_chain.dart';
import 'package:foreman_app/screens/undo_pill.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

/// What Didi can do with any piece of work, wherever its card shows.
class WorkActions {
  const WorkActions({
    required this.build,
    required this.startAnyway,
    required this.changePlan,
    required this.answerRequest,
    required this.pickDesign,
    required this.openThread,
    required this.openPage,
    required this.close,
    required this.reopen,
  });

  /// Connects them to the client. [run] keeps what goes wrong for the screen to show.
  WorkActions.through(
    ForemanClient client, {
    required Future<bool> Function(Future<void>) run,
    required Future<void> Function(Uri page) openPage,
    required this.openThread,
  }) : build = ((workId, version) => run(client.buildPlan(workId, version))),
       startAnyway = ((workId) => run(client.startAnyway(workId))),
       answerRequest = ((requestId, answer) =>
           run(client.answerRequest(requestId, answer))),
       pickDesign = ((workId, option) =>
           run(client.pickDesign(workId, option))),
       // A plan changes by talking about it.
       changePlan = openThread,
       close = ((workId, mark, reason) =>
           run(client.closePlan(workId, mark, reason: reason))),
       reopen = ((workId) => run(client.reopenPlan(workId))),
       openPage = ((page) => run(openPage(page)));

  final void Function(String workId, int planVersion) build;
  final void Function(String workId) startAnyway;
  final void Function(String workId) changePlan;

  /// Whether the answer was taken.
  final Future<bool> Function(String requestId, Answer answer) answerRequest;
  final void Function(String workId, String option) pickDesign;
  final void Function(String workId) openThread;

  /// Opens a page outside the app.
  final void Function(Uri page) openPage;

  /// Whether it was closed.
  final Future<bool> Function(String workId, CloseMark mark, String reason)
  close;
  final void Function(String workId) reopen;

  WorkActions changingPlanWith(VoidCallback change) =>
      _copyWith(changePlan: (_) => change());

  /// For a list that a closed plan leaves. In a chat its card stays where it is, so "Reopen" there
  /// is enough.
  WorkActions offeringUndo(BuildContext context, ForemanClient client) =>
      _copyWith(
        close: (workId, mark, reason) async {
          final taken = await close(workId, mark, reason);
          if (taken && context.mounted) {
            showUndoPill(
              context,
              'Plan closed',
              undo: () => client.reopenPlan(workId),
            );
          }
          return taken;
        },
      );

  WorkActions _copyWith({
    void Function(String workId)? changePlan,
    Future<bool> Function(String workId, CloseMark mark, String reason)? close,
  }) => WorkActions(
    build: build,
    startAnyway: startAnyway,
    changePlan: changePlan ?? this.changePlan,
    close: close ?? this.close,
    reopen: reopen,
    answerRequest: answerRequest,
    pickDesign: pickDesign,
    openThread: openThread,
    openPage: openPage,
  );
}

/// The card of one piece of work in the workspace, connected to what Didi can do with it.
class WorkCardFor extends StatelessWidget {
  const WorkCardFor(
    this.workId, {
    required this.workspace,
    required this.actions,
    this.look = WorkCardLook.card,
    this.inOwnThread = false,
    super.key,
  });

  final String workId;
  final Workspace workspace;
  final WorkActions actions;
  final WorkCardLook look;
  final bool inOwnThread;

  @override
  Widget build(BuildContext context) {
    final work = workspace.works.where((work) => work.id == workId).firstOrNull;
    if (work == null) return const SizedBox.shrink();
    return WorkCard(
      work: work,
      projectName: projectName(workspace, work.projectId),
      paused: isPaused(workspace, work),
      today: workspace.today,
      look: look,
      inOwnThread: inOwnThread,
      waitsOn: [
        for (final Blocker(workId: id, :title, :ended) in work.waitsOn)
          if (ended) ChainLink.stopped(title) else _linked(id),
      ],
      holdsUp: [
        for (final other in heldUpBy(workspace, work)) _linked(other.id),
      ],
      actions: WorkCardActions(
        build: () => actions.build(workId, work.planVersion),
        startAnyway: () => actions.startAnyway(workId),
        change: () => actions.changePlan(workId),
        pickDesign: (option) => actions.pickDesign(workId, option),
        openThread: () => actions.openThread(workId),
        answerRequest: actions.answerRequest,
        openPage: actions.openPage,
        close: (mark, reason) => actions.close(workId, mark, reason),
        reopen: () => actions.reopen(workId),
      ),
    );
  }

  Widget _linked(String id) => ChainLink(
    child: WorkCardFor(
      id,
      key: ValueKey(id),
      workspace: workspace,
      actions: actions,
      look: WorkCardLook.brief,
    ),
  );
}
