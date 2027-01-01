import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// A screen that Didi shapes: one large picture, and under it the choices for each of its parts.
/// Every tap changes the picture at once. Only the button sends the choices to the team.
class DrawingCard extends StatefulWidget {
  const DrawingCard(
    this.drawing, {
    required this.picture,
    required this.onPick,
    super.key,
  });

  final Drawing drawing;

  /// The picture with these choices on, as an index for each part. The label is what a screen reader
  /// says for it.
  final Widget Function(List<int> choices, String label) picture;

  /// Whether the choices were taken.
  final Future<bool> Function(List<int> choices) onPick;

  @override
  State<DrawingCard> createState() => _DrawingCardState();
}

class _DrawingCardState extends State<DrawingCard>
    with AutomaticKeepAliveClientMixin {
  late List<int> _choices =
      widget.drawing.picked ??
      [for (final part in widget.drawing.parts) part.first];
  bool _sending = false;

  /// What is chosen and not sent yet stays while Didi reads further up.
  @override
  bool get wantKeepAlive => true;

  void _choose(int part, int choice) => setState(
    () => _choices = [
      for (final (index, before) in _choices.indexed)
        index == part ? choice : before,
    ],
  );

  Future<void> _send() async {
    setState(() => _sending = true);
    await widget.onPick(_choices);
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = context.colors;
    final DrawingCard(:drawing, :picture) = widget;
    final Drawing(:title, :height, :parts, :picked) = drawing;
    final isSent =
        picked != null &&
        parts.indexed.every(((int, Object) entry) {
          return picked[entry.$1] == _choices[entry.$1];
        });
    final chosen = [
      for (final (index, part) in parts.indexed) part.choices[_choices[index]],
    ].join(', ');
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.line),
        borderRadius: Corners.card,
        boxShadow: Shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: Drawing.width / height,
            child: ColoredBox(
              color: colors.page,
              child: picture(_choices, 'Picture of $title: $chosen'),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.s3,
              children: [
                for (final (index, part) in parts.indexed)
                  _Part(
                    part,
                    chosen: _choices[index],
                    onChoose: (choice) => _choose(index, choice),
                  ),
                if (isSent)
                  const _Sent()
                else
                  FilledButton(
                    onPressed: _sending ? null : _send,
                    child: Text(
                      picked == null ? 'Use this design' : 'Use this one now',
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What can be chosen for one part, side by side.
class _Part extends StatelessWidget {
  const _Part(this.part, {required this.chosen, required this.onChoose});

  final DrawingPart part;
  final int chosen;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    final DrawingPart(:name, :choices) = part;
    final options = [
      for (final (index, choice) in choices.indexed)
        _Choice(
          choice,
          isChosen: index == chosen,
          onTap: () => onChoose(index),
        ),
    ];
    // Large text needs a line for each.
    final isNarrow = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          ExcludeSemantics(child: Text(name, style: context.text.labelMedium)),
          if (isNarrow)
            ...options
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  for (final option in options) Expanded(child: option),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice(this.label, {required this.isChosen, required this.onTap});

  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tappable(
      onTap: onTap,
      selected: isChosen,
      color: isChosen ? colors.soft : null,
      border: BorderSide(
        color: isChosen ? colors.text : colors.control,
        width: isChosen ? 2 : 1,
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: touchTarget),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.s2,
          vertical: Space.s1,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.text.labelMedium!.copyWith(
            fontWeight: isChosen ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// In place of the button, as tall as it, so nothing moves.
class _Sent extends StatelessWidget {
  const _Sent();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Space.s2,
        children: [
          SizedBox.square(
            dimension: 20,
            child: LineIcon(LineIcons.check, color: context.colors.switchOn),
          ),
          Flexible(
            child: Text(
              'The team has this design',
              style: context.text.labelLarge,
            ),
          ),
        ],
      ),
    ),
  );
}
