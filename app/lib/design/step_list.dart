import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart' hide Step;

/// The steps of a build. The current one starts open; a tap opens or closes any of them.
class StepList extends StatefulWidget {
  const StepList(this.steps, {required this.persona, super.key});

  final List<Step> steps;

  /// Whose colour the markers take.
  final Persona persona;

  @override
  State<StepList> createState() => _StepListState();
}

class _StepListState extends State<StepList> {
  /// The steps Didi opened or closed by hand.
  final _toggled = <int>{};

  void _toggle(int index) => setState(() {
    if (!_toggled.remove(index)) _toggled.add(index);
  });

  @override
  Widget build(BuildContext context) {
    final StepList(:steps, :persona) = widget;
    return Column(
      children: [
        for (final (index, step) in steps.indexed)
          _StepRow(
            step,
            persona: persona,
            isLast: index == steps.length - 1,
            open:
                (stepState(step) == TaskState.active) !=
                _toggled.contains(index),
            onToggle: () => _toggle(index),
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow(
    this.step, {
    required this.persona,
    required this.isLast,
    required this.open,
    required this.onToggle,
  });

  static const double _marker = 23;

  final Step step;
  final Persona persona;
  final bool isLast;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final state = stepState(step);
    return Stack(
      children: [
        // The line from this step's marker to the next.
        if (!isLast)
          Positioned(
            top: 34,
            bottom: -10,
            left: _marker / 2 - 1.5,
            width: 3,
            child: ColoredBox(
              color: state == TaskState.done
                  ? colors.ink(persona)
                  : colors.line,
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 11,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: _Marker(state, persona: persona, size: _marker),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Tappable(
                    onTap: onToggle,
                    expanded: open,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: touchTarget),
                      child: Row(
                        spacing: Space.s2,
                        children: [
                          Expanded(
                            child: Text(
                              step.title,
                              style: context.text.bodyLarge!.copyWith(
                                color: state == TaskState.todo
                                    ? colors.textMuted
                                    : null,
                                fontWeight: state == TaskState.active
                                    ? FontWeight.w700
                                    : null,
                              ),
                            ),
                          ),
                          LineIcon(
                            LineIcons.chevron,
                            flipped: open,
                            color: colors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (open)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: Space.s3),
                      child: Column(
                        spacing: 10,
                        children: [
                          for (final task in step.tasks)
                            _TaskRow(task, step: step, persona: persona),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow(this.task, {required this.step, required this.persona});

  final Task task;
  final Step step;
  final Persona persona;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Task(:text, :state, :note) = task;
    final waits = state == TaskState.todo;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 9,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: _Marker(state, persona: persona, size: 17),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              Text(
                text,
                style: context.text.labelMedium!.copyWith(
                  color: waits ? colors.textMuted : null,
                ),
              ),
              if (!waits && note != null) _Note(note, step.persona),
            ],
          ),
        ),
      ],
    );
  }
}

/// What a persona wrote down about a task.
class _Note extends StatelessWidget {
  const _Note(this.text, this.persona);

  final String text;
  final Persona persona;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 7,
      children: [
        PersonaAvatar(persona, size: PersonaAvatarSize.tiny),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: persona.displayName,
                  style: TextStyle(
                    color: context.colors.ink(persona),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: ' $text'),
              ],
            ),
            style: context.text.bodySmall!.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker(this.state, {required this.persona, required this.size});

  final TaskState state;
  final Persona persona;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: switch (state) {
        TaskState.done => 'Done',
        TaskState.active => 'Now',
        TaskState.todo => 'Not started',
      },
      child: CustomPaint(
        size: Size.square(size),
        painter: _MarkerPainter(state, context.colors, persona),
      ),
    );
  }
}

/// A ring for what waits, a thick one for what is going on, a filled one with a tick for what is
/// done, so the state does not depend on colour.
class _MarkerPainter extends CustomPainter {
  const _MarkerPainter(this.state, this.colors, this.persona);

  final TaskState state;
  final ForemanColors colors;
  final Persona persona;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final ink = colors.ink(persona);
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = state == TaskState.todo ? colors.control : ink,
    );
    if (state != TaskState.done) {
      final edge = state == TaskState.todo ? 2.0 : size.width * 0.3;
      canvas.drawCircle(center, radius - edge, Paint()..color = colors.card);
      return;
    }
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.29, size.height * 0.52)
        ..lineTo(size.width * 0.44, size.height * 0.67)
        ..lineTo(size.width * 0.72, size.height * 0.36),
      Paint()
        ..color = colors.card
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_MarkerPainter old) =>
      old.state != state || old.colors != colors || old.persona != persona;
}
