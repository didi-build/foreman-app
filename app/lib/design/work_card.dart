import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/choice_list.dart';
import 'package:foreman_app/design/close_plan.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/request_card.dart';
import 'package:foreman_app/design/said.dart';
import 'package:foreman_app/design/show_whole.dart';
import 'package:foreman_app/design/step_list.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

/// What Didi can do with one piece of work from its card.
class WorkCardActions {
  const WorkCardActions({
    required this.build,
    required this.change,
    required this.pickDesign,
    required this.openThread,
    required this.answerRequest,
    required this.openPage,
    required this.close,
    required this.reopen,
  });

  final VoidCallback build;
  final VoidCallback change;
  final ValueChanged<String> pickDesign;
  final VoidCallback openThread;

  /// Whether the answer was taken.
  final Future<bool> Function(String requestId, Answer answer) answerRequest;

  /// Opens a page outside the app.
  final ValueChanged<Uri> openPage;

  /// Whether it was closed.
  final Future<bool> Function(CloseMark mark, String reason) close;
  final VoidCallback reopen;
}

/// One piece of work, the same card in the main chat, in its thread and on the Needs me and Plans
/// pages. A tap opens it in place, with what was settled, the steps and the notes the personas left.
class WorkCard extends StatefulWidget {
  const WorkCard({
    required this.work,
    required this.projectName,
    required this.paused,
    required this.today,
    required this.actions,
    this.inOwnThread = false,
    super.key,
  });

  final Work work;
  final String projectName;
  final bool paused;

  /// Today, as YYYY-MM-DD.
  final String today;
  final WorkCardActions actions;

  /// In the work's own thread the card starts open and has no button to open that thread.
  final bool inOwnThread;

  @override
  State<WorkCard> createState() => _WorkCardState();
}

class _WorkCardState extends State<WorkCard>
    with AutomaticKeepAliveClientMixin {
  late bool _open = widget.inOwnThread;

  /// Didi is choosing how to close the plan.
  bool _isClosing = false;

  /// A card Didi opened or closed stays so when it scrolls out of sight.
  @override
  bool get wantKeepAlive => _isClosing || _open != widget.inOwnThread;

  void _toggle() {
    setState(() {
      _open = !_open;
      _isClosing = false;
    });
    updateKeepAlive();
  }

  void _setClosing(bool isClosing) {
    setState(() => _isClosing = isClosing);
    updateKeepAlive();
  }

  Future<bool> _close(CloseMark mark, String reason) async {
    final taken = await widget.actions.close(mark, reason);
    // The same card may come back open.
    if (taken && mounted) _setClosing(false);
    return taken;
  }

  void _showWhole() {
    if (mounted && _open) showWhole(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final WorkCard(:work, :paused, :actions, :inOwnThread) = widget;
    if (work.closed case final closed?) {
      return ClosedPlanCard(
        title: work.title,
        projectName: widget.projectName,
        closed: closed,
        today: widget.today,
        onReopen: actions.reopen,
      );
    }
    final status = statusOf(work, paused: paused);
    return SurfaceCard(
      edge: context.colors.edge(status.persona),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Tappable(
              onTap: _toggle,
              expanded: _open,
              child: _Head(
                work: work,
                projectName: widget.projectName,
                status: status,
                showsTeam: !inOwnThread,
                open: _open,
              ),
            ),
            AnimatedSize(
              duration: Motion.quick,
              curve: Motion.ease,
              alignment: Alignment.topCenter,
              onEnd: _showWhole,
              child: _open
                  ? Padding(
                      padding: const EdgeInsets.only(top: Space.s3),
                      child: _isClosing
                          ? ClosePlanForm(
                              openSteps: work.steps
                                  .where(
                                    (step) => stepState(step) != TaskState.done,
                                  )
                                  .length,
                              onClose: _close,
                              onKeep: () => _setClosing(false),
                            )
                          : _Details(work: work, persona: status.persona),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
        if (!_isClosing) ...[
          ...switch (work.need) {
            DesignPick(:final options) => [
              DesignOptions(options, onPick: actions.pickDesign),
            ],
            final OpenRequests need => [_Requests(need, actions: actions)],
            PlanApproval() => [
              Row(
                spacing: Space.s2,
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: actions.build,
                      child: const Text('Build it'),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: actions.change,
                    child: const Text('Change'),
                  ),
                ],
              ),
            ],
            Question() when !inOwnThread => [
              FilledButton(
                onPressed: actions.openThread,
                child: const Text('Answer in the thread'),
              ),
            ],
            Question() || null => const [],
          },
          if (_open && !inOwnThread && work.need is! Question)
            OutlinedButton(
              onPressed: actions.openThread,
              child: const Text('Open the thread'),
            ),
          if (_open && work.canClose)
            TextButton(
              onPressed: () => _setClosing(true),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.textMuted,
              ),
              child: const Text('Close this plan'),
            ),
        ],
      ],
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({
    required this.work,
    required this.projectName,
    required this.status,
    required this.showsTeam,
    required this.open,
  });

  final Work work;
  final String projectName;
  final WorkStatus status;
  final bool showsTeam;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final WorkStatus(:persona, :progress) = status;
    final small = context.text.bodySmall!.copyWith(color: colors.textMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s2,
      children: [
        Row(
          spacing: Space.s2,
          children: [
            if (showsTeam && work.team.isNotEmpty)
              PersonaStack(work.team, edge: colors.card),
            Expanded(child: Text(projectName, style: small)),
            Text(status.phase, style: small),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: Text(
                work.title,
                style: context.text.titleMedium!.copyWith(height: 1.2),
              ),
            ),
            LineIcon(LineIcons.chevron, flipped: open, color: colors.textMuted),
          ],
        ),
        if (progress != null) ShareBar(progress, color: colors.ink(persona)),
        Row(
          spacing: Space.s2,
          children: [
            PersonaAvatar(
              persona,
              size: PersonaAvatarSize.small,
              busy: status.active,
            ),
            Expanded(child: Text(status.text, style: context.text.labelMedium)),
          ],
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.work, required this.persona});

  final Work work;
  final Persona persona;

  @override
  Widget build(BuildContext context) {
    final Work(:settled, :steps, :plan, :chatCostUsd) = work;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (settled.isNotEmpty)
          _Section('What we settled', [
            for (final Settled(:persona, :text) in settled) Said(persona, text),
          ])
        else if (work.working == null)
          Text(
            'Nothing settled yet. It fills in as you answer.',
            style: context.text.bodySmall!.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        if (plan != null) _Section('The plan', [Text(plan.plan)]),
        if (plan != null) _Section('Why', [Text(plan.productDirection)]),
        if (steps.isNotEmpty)
          _Section('Progress', [StepList(steps, persona: persona)]),
        if (chatCostUsd != null && chatCostUsd > 0)
          Text(
            'Talking about it cost ${formatUsd(chatCostUsd)}',
            style: context.text.bodySmall!.copyWith(
              color: context.colors.textMuted,
            ),
          ),
      ],
    );
  }
}

/// What Foreman asks Didi, each with its answer. The ones the app cannot take come last, over the
/// button to the page that can.
class _Requests extends StatelessWidget {
  const _Requests(this.need, {required this.actions});

  final OpenRequests need;
  final WorkCardActions actions;

  @override
  Widget build(BuildContext context) {
    final OpenRequests(:requests, :answerPage) = need;
    final elsewhere = requests.where((request) => request.form == null);
    return _Section('Needs you', [
      for (final request in requests)
        if (request.form case final form?)
          RequestCard(
            request,
            form: form,
            key: ValueKey(request.id),
            onSend: (answer) => actions.answerRequest(request.id, answer),
            onOpenPage: actions.openPage,
          ),
      for (final Request(:persona, :text) in elsewhere) Said(persona, text),
      if (elsewhere.isNotEmpty)
        FilledButton(
          onPressed: () => actions.openPage(Uri.parse(answerPage)),
          child: const Text('Answer in Windmill'),
        ),
    ]);
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.text.labelMedium!.copyWith(
              color: context.colors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}
