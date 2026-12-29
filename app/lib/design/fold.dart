import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// What opens in place under the control that opens it. While it is closed, [child] is not there.
class Fold extends StatelessWidget {
  const Fold({
    required this.isOpen,
    required this.child,
    this.onMoved,
    super.key,
  });

  final bool isOpen;
  final Widget child;

  /// Called when it has opened or closed.
  final VoidCallback? onMoved;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: Motion.quick,
      curve: Motion.ease,
      alignment: Alignment.topCenter,
      onEnd: onMoved,
      child: isOpen ? child : const SizedBox(width: double.infinity),
    );
  }
}
