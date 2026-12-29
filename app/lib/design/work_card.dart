import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/card_section.dart';
import 'package:foreman_app/design/choice_list.dart';
import 'package:foreman_app/design/close_plan.dart';
import 'package:foreman_app/design/fold.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/request_card.dart';
import 'package:foreman_app/design/said.dart';
import 'package:foreman_app/design/show_whole.dart';
import 'package:foreman_app/design/sliding_text.dart';
import 'package:foreman_app/design/step_list.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/turn_mark.dart';
import 'package:foreman_app/design/work_chain.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

/// What Didi can do with one piece of work from its card.
class WorkCardActions {
  const WorkCardActions({
    required this.build,
    required this.startAnyway,
    required this.change,
    required this.pickDesign,
    required this.openThread,
    required this.answerRequest,
    required this.openPage,
    required this.close,
    required this.reopen,
  });

  final VoidCallback build;

  /// Starts an approved plan without waiting for other work.
  final VoidCallback startAnyway;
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

enum WorkCardLook {
  /// In a chat: what needs Didi shows before it is opened.
  card,

  /// In a list: one row until it is opened.
  row,

  /// Inside the menu or another work's card: a row that opens to what Didi can do and no more.
  brief,
}

/// One piece of work, wherever it shows. A tap opens it in place, with what was settled, the steps
/// and the notes the personas left.
class WorkCard extends StatefulWidget {
  const WorkCard({
    required this.work,
    required this.projectName,
    required this.paused,
    required this.today,
    required this.actions,
    this.look = WorkCardLook.card,
    this.inOwnThread = false,
    this.waitsOn = const [],
    this.holdsUp = const [],
    super.key,
  });

  final Work work;
  final String projectName;
  final bool paused;

  /// Today, as YYYY-MM-DD.
  final String today;
  final WorkCardActions actions;
  final WorkCardLook look;

  /// In the work's own thread the card starts open and has no button to open that thread.
  final bool inOwnThread;

  /// What has to be done before this starts.
  final List<Widget> waitsOn;

  /// The approved plans that start after this.
  final List<Widget> holdsUp;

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
    final WorkCard(:work, :paused, :look) = widget;
    if (work.closed case final closed?) {
      return ClosedPlanCard(
        title: work.title,
        projectName: widget.projectName,
        closed: closed,
        today: widget.today,
        onReopen: widget.actions.reopen,
      );
    }
    final status = statusOf(work, paused: paused);
    final hasDetails = look == WorkCardLook.row;
    // Didi reads a plan before saying yes to it. Anything else that is asked comes first.
    final readsFirst = work.need is PlanApproval;
    return switch (look) {
      WorkCardLook.card => SurfaceCard(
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
                  showsTeam: !widget.inOwnThread,
                  open: _open,
                ),
              ),
              Fold(
                isOpen: _open,
                onMoved: _showWhole,
                child: Padding(
                  padding: const EdgeInsets.only(top: Space.s3),
                  child: _details(status),
                ),
              ),
            ],
          ),
          if (!_isClosing) ...[..._asks(), ..._ways()],
        ],
      ),
      WorkCardLook.row || WorkCardLook.brief => _RowSurface(
        look: look,
        isOpen: _open,
        needsDidi: work.need != null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RowHead(
              work: work,
              line: lineOf(work, status, holdsUp: widget.holdsUp.length),
              projectName: look == WorkCardLook.row ? widget.projectName : null,
              status: status,
              turn: turnOf(work, paused: paused),
              isOpen: _open,
              onTap: _toggle,
            ),
            Fold(
              isOpen: _open,
              onMoved: _showWhole,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, Space.s1, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.s3,
                  children: [
                    if (_isClosing)
                      _details(status)
                    else ...[
                      if (hasDetails && readsFirst) _details(status),
                      ..._asks(),
                      if (hasDetails && !readsFirst) _details(status),
                      ..._ways(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    };
  }

  Widget _details(WorkStatus status) {
    final work = widget.work;
    return _isClosing
        ? ClosePlanForm(
            openSteps: work.steps
                .where((step) => stepState(step) != TaskState.done)
                .length,
            onClose: _close,
            onKeep: () => _setClosing(false),
          )
        : _Details(work: work, persona: status.persona);
  }

  /// How a plan that waits for other work starts.
  List<Widget> _start() {
    final WorkCard(:work, :actions) = widget;
    return switch (work.need) {
      StoppedBlocker() => [
        Text(
          'It would wait forever. Start it anyway, or leave it as it is.',
          style: context.text.bodyMedium,
        ),
        FilledButton(
          onPressed: actions.startAnyway,
          child: const Text('Start it anyway'),
        ),
      ],
      null when _open && isBlocked(work) => [
        Text(startsOnceDone(work), style: context.text.bodyMedium),
        OutlinedButton(
          onPressed: actions.startAnyway,
          child: const Text('Start it anyway'),
        ),
      ],
      _ => const [],
    };
  }

  /// What Didi can answer or decide.
  List<Widget> _asks() {
    final WorkCard(:work, :actions, :look, :inOwnThread, :waitsOn, :holdsUp) =
        widget;
    final showsChain =
        _open &&
        look != WorkCardLook.brief &&
        (waitsOn.isNotEmpty || holdsUp.isNotEmpty);
    return [
      if (showsChain)
        WorkChain(waitsOn: waitsOn, start: _start(), holdsUp: holdsUp)
      else
        ..._start(),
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
        Question() || StoppedBlocker() || null => const [],
      },
    ];
  }

  /// The ways out of an open card.
  List<Widget> _ways() {
    final WorkCard(:work, :actions, :look, :inOwnThread) = widget;
    return [
      if (_open && !inOwnThread && work.need is! Question)
        _QuietButton('Talk about it', onTap: actions.openThread),
      if (_open && look != WorkCardLook.brief && work.canClose)
        _QuietButton('Close this plan', onTap: () => _setClosing(true)),
    ];
  }
}

class _QuietButton extends StatelessWidget {
  const _QuietButton(this.label, {required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(foregroundColor: context.colors.textMuted),
    child: Text(label),
  );
}

/// What a row stands on. In the menu it stands on the menu's own tile until it is opened.
class _RowSurface extends StatelessWidget {
  const _RowSurface({
    required this.look,
    required this.isOpen,
    required this.needsDidi,
    required this.child,
  });

  final WorkCardLook look;
  final bool isOpen;
  final bool needsDidi;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isBrief = look == WorkCardLook.brief;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: !isBrief
            ? colors.card
            : isOpen
            ? colors.soft
            : null,
        border: isBrief
            ? null
            : needsDidi
            ? Border.all(color: colors.action, width: 2)
            : Border.all(color: isOpen ? colors.control : colors.line),
        borderRadius: isBrief ? Corners.small : Corners.card,
      ),
      child: child,
    );
  }
}

/// Who, what and how far, in one row.
class _RowHead extends StatelessWidget {
  const _RowHead({
    required this.work,
    required this.line,
    required this.projectName,
    required this.status,
    required this.turn,
    required this.isOpen,
    required this.onTap,
  });

  final Work work;
  final String line;

  /// Null where the project does not matter.
  final String? projectName;
  final WorkStatus status;
  final Turn turn;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final about = projectName == null ? line : '$projectName. $line';
    final needsYou = turn == Turn.didi ? ', needs you' : '';
    return Tappable(
      onTap: onTap,
      expanded: isOpen,
      label: '${work.title}$needsYou. $about',
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Space.s2),
        child: Row(
          spacing: 10,
          children: [
            PersonaStack(
              work.need == null ? [status.persona] : personasWaiting(work),
              edge: colors.card,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SlidingText(
                    work.title,
                    style: context.text.labelMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    about,
                    maxLines: isOpen ? null : 2,
                    overflow: isOpen ? null : TextOverflow.ellipsis,
                    style: context.text.labelSmall!.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 20,
              child: Center(
                child: isOpen
                    ? LineIcon(
                        LineIcons.chevron,
                        flipped: true,
                        size: 20,
                        color: colors.textMuted,
                      )
                    : work.stage == WorkStage.done
                    ? LineIcon(
                        LineIcons.check,
                        size: 18,
                        color: colors.textMuted,
                      )
                    : TurnMark(turn, progress: status.progress),
              ),
            ),
          ],
        ),
      ),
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
        // A request says who waits and why itself.
        if (work.need is! OpenRequests)
          Row(
            spacing: Space.s2,
            children: [
              PersonaAvatar(
                persona,
                size: PersonaAvatarSize.small,
                busy: status.active,
              ),
              Expanded(
                child: Text(status.text, style: context.text.labelMedium),
              ),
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
          CardSection('What we settled', [
            for (final Settled(:persona, :text) in settled) Said(persona, text),
          ])
        else if (work.working == null)
          Text(
            'Nothing settled yet. It fills in as you answer.',
            style: context.text.bodySmall!.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        if (plan != null) CardSection('The plan', [Text(plan.plan)]),
        if (plan != null) CardSection('Why', [Text(plan.productDirection)]),
        if (steps.isNotEmpty)
          CardSection('Progress', [StepList(steps, persona: persona)]),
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

/// What Foreman asks Didi, each with its answers, over the button to the page that takes the ones
/// the app cannot.
class _Requests extends StatelessWidget {
  const _Requests(this.need, {required this.actions});

  final OpenRequests need;
  final WorkCardActions actions;

  @override
  Widget build(BuildContext context) {
    final OpenRequests(:requests, :answerPage) = need;
    return CardSection('Needs you', [
      for (final request in requests)
        RequestCard(
          request,
          key: ValueKey(request.id),
          onSend: (answer) => actions.answerRequest(request.id, answer),
          onOpenPage: actions.openPage,
        ),
      if (requests.any((request) => request.options.isEmpty))
        FilledButton(
          onPressed: () => actions.openPage(Uri.parse(answerPage)),
          child: const Text('Answer in Windmill'),
        ),
    ]);
  }
}
