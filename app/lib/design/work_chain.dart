import 'package:foreman_app/design/card_section.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Where a plan stands between others: what it waits for, how it starts, and what it holds up,
/// joined by a line.
class WorkChain extends StatelessWidget {
  const WorkChain({
    required this.waitsOn,
    required this.start,
    required this.holdsUp,
    super.key,
  });

  final List<Widget> waitsOn;

  /// When it starts and how Didi starts it now. Empty for a plan that waits for nothing, or that
  /// Didi has not approved.
  final List<Widget> start;
  final List<Widget> holdsUp;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (waitsOn.isNotEmpty) CardSection('Waits for', waitsOn),
        if (start.isNotEmpty) ...[
          const _Joint(),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.soft,
              borderRadius: Corners.small,
            ),
            child: Padding(
              padding: const EdgeInsets.all(Space.s3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.s2,
                children: start,
              ),
            ),
          ),
          if (holdsUp.isNotEmpty) const _Joint(),
        ] else if (waitsOn.isNotEmpty && holdsUp.isNotEmpty)
          const SizedBox(height: Space.s3),
        if (holdsUp.isNotEmpty) CardSection('Holds up', holdsUp),
      ],
    );
  }
}

class _Joint extends StatelessWidget {
  const _Joint();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(width: 3, height: 14, color: context.colors.control),
  );
}

/// The frame of another piece of work in a chain.
class ChainLink extends StatelessWidget {
  const ChainLink({required this.child, super.key});

  /// Work that is over and was not finished, which has nothing to open.
  ChainLink.stopped(String title, {super.key}) : child = _Stopped(title);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: touchTarget),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.line),
        borderRadius: Corners.small,
      ),
      child: child,
    );
  }
}

class _Stopped extends StatelessWidget {
  const _Stopped(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Space.s3),
    child: Text('$title (stopped)', style: context.text.labelMedium),
  );
}
