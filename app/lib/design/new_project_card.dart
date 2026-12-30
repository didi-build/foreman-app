import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// A project the team would set up. "Create project" makes everything at once, so what can't be
/// taken back is said above it. After the tap the card shows what is there already.
class NewProjectCard extends StatefulWidget {
  const NewProjectCard(
    this.project, {
    required this.proposedBy,
    required this.isPaused,
    required this.onCreate,
    required this.onChange,
    super.key,
  });

  final NewProject project;
  final Persona proposedBy;

  /// Whether everything is paused, so nothing is made for now.
  final bool isPaused;

  /// Whether the tap was taken.
  final Future<bool> Function() onCreate;

  /// Didi wants something on the card to be different.
  final VoidCallback onChange;

  @override
  State<NewProjectCard> createState() => _NewProjectCardState();
}

class _NewProjectCardState extends State<NewProjectCard> {
  bool _sending = false;

  Future<void> _create() async {
    setState(() => _sending = true);
    await widget.onCreate();
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final NewProjectCard(:project, :proposedBy, :isPaused, :onChange) = widget;
    final NewProject(:name, :purpose, :state, :parts) = project;
    final create = _sending ? null : _create;
    return SurfaceCard(
      edge: context.colors.edge(proposedBy),
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              _Quiet(state == NewProjectState.made ? 'Project' : 'New project'),
              Text(name, style: context.text.titleMedium),
              if (state == NewProjectState.open) Text(purpose),
            ],
          ),
        ),
        ...switch (state) {
          NewProjectState.open || NewProjectState.replaced => [
            _Facts(project),
            const _Quiet(
              "The code is public. The address can't change later. You can "
              'archive the project, but not delete it yet.',
            ),
            Row(
              spacing: Space.s2,
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: create,
                    child: const Text(
                      'Create project',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: onChange,
                  child: const Text('Change'),
                ),
              ],
            ),
          ],
          NewProjectState.making => [
            _Parts(parts),
            _Quiet(
              isPaused
                  ? 'Everything is paused, so this waits.'
                  : 'You can start planning while this finishes.',
            ),
          ],
          NewProjectState.stopped => [
            _Parts(parts),
            Text(project.problem),
            if (project.canTryAgain)
              FilledButton(onPressed: create, child: const Text('Try again')),
          ],
          NewProjectState.made => [_Parts(parts), _Quiet(project.address)],
        },
      ],
    );
  }
}

class _Quiet extends StatelessWidget {
  const _Quiet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.text.bodySmall!.copyWith(color: context.colors.textMuted),
  );
}

/// What is decided by creating it.
class _Facts extends StatelessWidget {
  const _Facts(this.project);

  final NewProject project;

  static String _yesOrNo(bool value) => value ? 'Yes' : 'No';

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: context.colors.line);
    final facts = {
      'Address': project.address,
      'Holds personal data': _yesOrNo(project.holdsPersonalData),
      'Stores photos or files': _yesOrNo(project.storesFiles),
    };
    return Column(
      children: [
        for (final MapEntry(key: label, value: value) in facts.entries)
          MergeSemantics(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: Space.s2),
              decoration: BoxDecoration(
                border: Border(
                  top: line,
                  bottom: label == facts.keys.last ? line : BorderSide.none,
                ),
              ),
              // A long address goes under its label.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: Space.s3,
                children: [
                  Text(
                    label,
                    style: context.text.bodyMedium!.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                  Text(value, style: context.text.bodyMedium),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Parts extends StatelessWidget {
  const _Parts(this.parts);

  final List<ProjectPart> parts;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      spacing: Space.s2,
      children: [
        for (final ProjectPart(:title, :done) in parts)
          Semantics(
            container: true,
            label: done ? '$title: done' : '$title: not there yet',
            excludeSemantics: true,
            child: Row(
              spacing: Space.s2,
              children: [
                SizedBox.square(
                  dimension: 20,
                  child: done
                      ? LineIcon(LineIcons.check, color: colors.switchOn)
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.control, width: 2),
                          ),
                        ),
                ),
                Expanded(
                  child: Text(
                    title,
                    style: context.text.bodyLarge!.copyWith(
                      color: done ? colors.textMuted : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
