import 'package:foreman_app/design/fold.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/team_guide.dart';
import 'package:material_ui/material_ui.dart';

const double _inset = 14;
const double _mark = 44;

/// How a plan gets built, as a path from one character to the next. A step opens in place to what
/// it starts with and hands over. Steps that a plan may skip sit together on a band that says why.
class PlanPath extends StatelessWidget {
  const PlanPath(this.path, {super.key});

  final List<PathStep> path;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: _inset),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.line),
        borderRadius: Corners.card,
        boxShadow: Shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s2,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _inset),
            child: Semantics(
              header: true,
              child: Text(
                'How a plan gets built',
                style: context.text.titleMedium,
              ),
            ),
          ),
          for (final (:onlyWhen, :steps) in pathParts(path))
            if (onlyWhen == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _inset),
                child: _steps(steps),
              )
            else
              _Band(onlyWhen, child: _steps(steps)),
        ],
      ),
    );
  }

  Widget _steps(List<PathStep> steps) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final step in steps) _StepRow(step, isLast: step == path.last),
    ],
  );
}

class _Band extends StatelessWidget {
  const _Band(this.title, {required this.child});

  final String title;
  final Widget child;

  static const double _margin = 6;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: _margin),
    padding: const EdgeInsets.symmetric(
      horizontal: _inset - _margin,
      vertical: Space.s2,
    ),
    decoration: BoxDecoration(
      color: context.colors.soft,
      borderRadius: Corners.small,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s2,
      children: [
        Text(
          title,
          style: context.text.bodySmall!.copyWith(
            color: context.colors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        child,
      ],
    ),
  );
}

class _StepRow extends StatefulWidget {
  const _StepRow(this.step, {required this.isLast});

  final PathStep step;
  final bool isLast;

  @override
  State<_StepRow> createState() => _StepRowState();
}

class _StepRowState extends State<_StepRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final PathStep(:persona, :handover) = widget.step;
    final colors = context.colors;
    return Stack(
      children: [
        // The line from this step's character to the next.
        if (!widget.isLast)
          Positioned(
            top: _mark + 2,
            bottom: 0,
            left: _mark / 2 - 1.5,
            width: 3,
            child: ColoredBox(color: colors.line),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.s1,
          children: [
            if (persona == null)
              const _You()
            else
              PersonaAvatar(persona, size: PersonaAvatarSize.asking),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: widget.isLast ? 0 : Space.s3),
                child: AnimatedContainer(
                  duration: Motion.quick,
                  padding: EdgeInsets.fromLTRB(
                    Space.s2,
                    _open ? Space.s2 : 0,
                    _open ? Space.s2 : 0,
                    _open ? Space.s3 : 0,
                  ),
                  decoration: BoxDecoration(
                    color: _open ? colors.bubble(persona!) : null,
                    borderRadius: Corners.small,
                  ),
                  child: handover == null
                      ? _StepTitle(widget.step)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Tappable(
                              onTap: () => setState(() => _open = !_open),
                              expanded: _open,
                              label: _spoken(widget.step),
                              child: _StepTitle(widget.step, isOpen: _open),
                            ),
                            Fold(
                              isOpen: _open,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _Fact('Starts with', handover.startsWith),
                                  _Fact('Hands over', handover.handsOver),
                                  _Fact(
                                    'When it goes wrong',
                                    handover.goesWrong,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The characters say whose step it is, so a screen reader gets their names.
String _spoken(PathStep step) {
  final others = step.others.map((persona) => persona.displayName).join(', ');
  return [
    '${step.persona!.displayName}: ${step.title}',
    step.detail,
    if (others.isNotEmpty) 'With $others',
  ].join('\n');
}

class _StepTitle extends StatelessWidget {
  const _StepTitle(this.step, {this.isOpen});

  final PathStep step;

  /// Null for a step with nothing to open.
  final bool? isOpen;

  @override
  Widget build(BuildContext context) {
    final PathStep(:title, :detail, :others, :persona) = step;
    final colors = context.colors;
    final isOpen = this.isOpen;
    final onColor = isOpen ?? false;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: touchTarget),
      child: Row(
        spacing: Space.s2,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: context.text.labelLarge!.copyWith(height: 1.3),
                ),
                Text(
                  detail,
                  style: context.text.bodySmall!.copyWith(
                    color: onColor ? null : colors.textMuted,
                  ),
                ),
                if (others.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.s1),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PersonaStack(
                        others,
                        edge: onColor
                            ? colors.bubble(persona!)
                            : step.onlyWhen == null
                            ? colors.card
                            : colors.soft,
                        size: PersonaAvatarSize.tiny,
                        overlap: 8,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isOpen != null)
            LineIcon(
              LineIcons.chevron,
              flipped: isOpen,
              color: onColor ? colors.text : colors.textMuted,
            ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.name, this.text);

  final String name;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.s2),
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name,
            style: context.text.bodySmall!.copyWith(
              color: context.colors.text.withValues(alpha: 0.75),
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(text, style: context.text.labelMedium),
        ],
      ),
    ),
  );
}

/// Marks Didi's own steps, in the colour of what Didi does.
class _You extends StatelessWidget {
  const _You();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // The step's own words start with "You".
    return ExcludeSemantics(
      child: Container(
        width: _mark,
        height: _mark,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: colors.action, shape: BoxShape.circle),
        child: Text(
          'You',
          textScaler: TextScaler.noScaling,
          style: context.text.bodySmall!.copyWith(
            color: colors.onAction,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
