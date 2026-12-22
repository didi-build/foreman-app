import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// One technical event. A tap shows its details, to copy for debugging.
class LogEntry extends StatefulWidget {
  const LogEntry(
    this.event, {
    required this.time,
    required this.onCopy,
    super.key,
  });

  final LogEvent event;

  /// When it happened, as Didi reads it.
  final String time;

  /// Answers whether the copy worked.
  final Future<bool> Function(LogEvent event) onCopy;

  @override
  State<LogEntry> createState() => _LogEntryState();
}

class _LogEntryState extends State<LogEntry> {
  bool _open = false;

  /// Null until Didi copies it.
  bool? _copied;

  Future<void> _copy() async {
    final copied = await widget.onCopy(widget.event);
    if (mounted) setState(() => _copied = copied);
  }

  @override
  Widget build(BuildContext context) {
    final LogEvent(:text, :level, :details) = widget.event;
    final about = details['item'] ?? details['repository'];
    final muted = context.text.bodySmall!.copyWith(
      color: context.colors.textMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tappable(
          onTap: () => setState(() => _open = !_open),
          expanded: _open,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.s3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                _Level(level),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: context.text.labelMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text([widget.time, ?about].join(', '), style: muted),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.only(left: 32, bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.s1,
              children: [
                for (final MapEntry(key: name, :value) in details.entries)
                  MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: Space.s3,
                      children: [
                        Expanded(flex: 2, child: Text(name, style: muted)),
                        Expanded(
                          flex: 5,
                          child: Text(value, style: context.text.bodySmall),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: Space.s1),
                OutlinedButton(
                  onPressed: _copy,
                  child: Text(switch (_copied) {
                    null => 'Copy for debugging',
                    true => 'Copied',
                    false => 'Copying did not work',
                  }),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A tick or an exclamation mark, so it does not depend on colour.
class _Level extends StatelessWidget {
  const _Level(this.level);

  final LogLevel level;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (label, color) = switch (level) {
      LogLevel.ok => ('Fine', colors.soft),
      LogLevel.warning => ('Warning', colors.warning),
      LogLevel.error => ('Problem', colors.problem),
    };
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Semantics(
        label: label,
        child: level == LogLevel.ok
            ? const LineIcon(LineIcons.check, size: 14)
            : ExcludeSemantics(
                child: Text(
                  '!',
                  textScaler: TextScaler.noScaling,
                  style: context.text.labelSmall!.copyWith(
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: colors.onAction,
                  ),
                ),
              ),
      ),
    );
  }
}
