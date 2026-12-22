import 'dart:math' as math;

import 'package:foreman_app/design/bar.dart';
import 'package:foreman_app/design/choice_list.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/pills.dart';
import 'package:foreman_app/design/quiet_note.dart';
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
    required this.answerElsewhere,
  });

  /// Null while a plan cannot be built from the app.
  final VoidCallback? build;
  final VoidCallback change;
  final ValueChanged<String> pickDesign;
  final VoidCallback openThread;

  /// Opens the page outside the app where a request is answered for now.
  final ValueChanged<Uri> answerElsewhere;
}

/// One piece of work, the same card in the main chat, in its thread and on the dashboard. A tap
/// opens it in place, with what was settled, the steps and the notes the personas left.
class WorkCard extends StatefulWidget {
  const WorkCard({
    required this.work,
    required this.projectName,
    required this.paused,
    required this.actions,
    this.inOwnThread = false,
    super.key,
  });

  final Work work;
  final String projectName;
  final bool paused;
  final WorkCardActions actions;

  /// In the work's own thread the card starts open and has no button to open that thread.
  final bool inOwnThread;

  @override
  State<WorkCard> createState() => _WorkCardState();
}

class _WorkCardState extends State<WorkCard>
    with AutomaticKeepAliveClientMixin {
  late bool _open = widget.inOwnThread;

  /// A card Didi opened or closed stays so when it scrolls out of sight.
  @override
  bool get wantKeepAlive => _open != widget.inOwnThread;

  void _toggle() {
    setState(() => _open = !_open);
    updateKeepAlive();
  }

  /// Brings what just opened into view, its top first, clear of the pills over the chat.
  void _showWhole() {
    if (!mounted || !_open) return;
    final box = context.findRenderObject()! as RenderBox;
    final room = Scrollable.maybeOf(context)?.position.viewportDimension;
    if (room == null) return;
    const clear = FloatingPills.height;
    box.showOnScreen(
      rect: Rect.fromLTWH(
        0,
        -clear,
        box.size.width,
        math.min(box.size.height + 2 * clear, room),
      ),
      duration: Motion.quick,
      curve: Motion.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final WorkCard(:work, :paused, :actions, :inOwnThread) = widget;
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
                      child: _Details(work: work, persona: status.persona),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
        ...switch (work.need) {
          DesignPick(:final options) => [
            DesignOptions(options, onPick: actions.pickDesign),
          ],
          OpenRequests(:final requests, :final answerPage) => [
            _Requests(
              requests,
              onAnswer: () => actions.answerElsewhere(Uri.parse(answerPage)),
            ),
          ],
          PlanApproval() when actions.build == null => [
            const QuietNote('Building a plan from here comes next.'),
            OutlinedButton(
              onPressed: actions.change,
              child: const Text('Change'),
            ),
          ],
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
            for (final Settled(:persona, :text) in settled)
              _Said(persona, text),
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

/// What Foreman asks Didi, and where to answer it until the app can.
class _Requests extends StatelessWidget {
  const _Requests(this.requests, {required this.onAnswer});

  final List<Request> requests;
  final VoidCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    return _Section('Needs you', [
      for (final Request(:persona, :text) in requests) _Said(persona, text),
      FilledButton(
        onPressed: onAnswer,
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

class _Said extends StatelessWidget {
  const _Said(this.persona, this.text);

  final Persona persona;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 9,
      children: [
        PersonaAvatar(persona, size: PersonaAvatarSize.small),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(text, semanticsLabel: '${persona.displayName}: $text'),
          ),
        ),
      ],
    );
  }
}
