import 'package:foreman_app/design/field_look.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// How Didi closes a plan, in place on its card. Only "Close it" does it.
class ClosePlanForm extends StatefulWidget {
  const ClosePlanForm({
    required this.openSteps,
    required this.onClose,
    required this.onKeep,
    super.key,
  });

  /// How many steps are not done.
  final int openSteps;

  /// Whether it was taken. When not, the form stays as Didi filled it in.
  final Future<bool> Function(CloseMark mark, String reason) onClose;
  final VoidCallback onKeep;

  @override
  State<ClosePlanForm> createState() => _ClosePlanFormState();
}

class _ClosePlanFormState extends State<ClosePlanForm> {
  final _reason = TextEditingController();
  CloseMark _mark = CloseMark.wontDo;
  bool _sending = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    setState(() => _sending = true);
    await widget.onClose(_mark, _reason.text.trim());
    if (mounted) setState(() => _sending = false);
  }

  String get _whatHappens {
    final asks = switch (widget.openSteps) {
      0 => 'It no longer asks you anything.',
      1 => 'The open step stops, and it no longer asks you anything.',
      final count =>
        'The $count open steps stop, and it no longer asks you anything.',
    };
    return '$asks You can reopen it any time.';
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.textMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s3,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Close this plan as',
            style: context.text.labelMedium!.copyWith(
              color: muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final mark in CloseMark.values)
          _MarkOption(
            mark,
            isPicked: mark == _mark,
            onPick: () => setState(() => _mark = mark),
          ),
        Semantics(
          label: 'Why',
          child: TextField(
            controller: _reason,
            minLines: 1,
            maxLines: 4,
            // The most that Foreman takes.
            maxLength: 2000,
            buildCounter: (
              _, {
              required currentLength,
              required isFocused,
              required maxLength,
            }) => null,
            textCapitalization: TextCapitalization.sentences,
            style: context.text.bodyLarge,
            cursorColor: context.colors.text,
            decoration: fieldLook(context, hint: 'Why? (optional)', corner: 14),
          ),
        ),
        Text(
          _whatHappens,
          style: context.text.bodySmall!.copyWith(color: muted),
        ),
        Row(
          spacing: Space.s2,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _sending ? null : _close,
                child: Text(_sending ? 'Closing' : 'Close it'),
              ),
            ),
            OutlinedButton(
              onPressed: widget.onKeep,
              child: const Text('Keep it'),
            ),
          ],
        ),
      ],
    );
  }
}

class _MarkOption extends StatelessWidget {
  const _MarkOption(this.mark, {required this.isPicked, required this.onPick});

  final CloseMark mark;
  final bool isPicked;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tappable(
      onTap: onPick,
      selected: isPicked,
      color: isPicked ? colors.soft : null,
      border: BorderSide(
        color: isPicked ? colors.text : colors.control,
        width: 1.5,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          spacing: Space.s3,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mark.label, style: context.text.labelLarge),
                  Text(
                    switch (mark) {
                      CloseMark.wontDo => 'Not needed any more',
                      CloseMark.alreadyDone => 'It was finished another way',
                    },
                    style: context.text.bodySmall!.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (isPicked) const LineIcon(LineIcons.check),
          ],
        ),
      ),
    );
  }
}

/// A plan that Didi closed: how, when and why, with the way back.
class ClosedPlanCard extends StatelessWidget {
  const ClosedPlanCard({
    required this.title,
    required this.projectName,
    required this.closed,
    required this.today,
    required this.onReopen,
    super.key,
  });

  final String title;
  final String projectName;
  final Closed closed;

  /// Today, as YYYY-MM-DD.
  final String today;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.textMuted;
    final small = context.text.bodySmall!.copyWith(color: muted);
    final Closed(:mark, :on, :reason) = closed;
    return SurfaceCard(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.s2,
          children: [
            Row(
              spacing: Space.s2,
              children: [
                Expanded(child: Text(projectName, style: small)),
                Text('${mark.label}, ${dateLabel(on, today)}', style: small),
              ],
            ),
            Text(
              title,
              style: context.text.titleMedium!.copyWith(
                height: 1.2,
                color: muted,
              ),
            ),
            if (reason.isNotEmpty) Text(reason, style: small),
          ],
        ),
        OutlinedButton(onPressed: onReopen, child: const Text('Reopen')),
      ],
    );
  }
}
