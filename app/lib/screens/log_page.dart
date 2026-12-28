import 'package:flutter/services.dart';
import 'package:foreman_app/design/empty_card.dart';
import 'package:foreman_app/design/log_entry.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/view_choice.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

enum _Filter {
  all('All'),
  problems('Problems'),
  runs('Runs'),
  github('GitHub'),
  system('System');

  const _Filter(this.label);

  final String label;

  bool matches(LogEvent event) => switch (this) {
    all => true,
    problems => event.level != LogLevel.ok,
    runs => event.area == LogArea.run,
    github => event.area == LogArea.github,
    system => event.area == LogArea.system,
  };
}

/// Technical events, newest first.
class LogPage extends StatefulWidget {
  const LogPage(this.events, {super.key});

  final List<LogEvent> events;

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  _Filter _filter = _Filter.all;

  Future<bool> _copy(LogEvent event) async {
    final text = [
      '${event.at.toIso8601String()} ${event.text}',
      for (final MapEntry(key: name, :value) in event.details.entries)
        '$name: $value',
    ].join('\n');
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return true;
    } on Exception {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = widget.events.where(_filter.matches).toList();
    return PageFrame.within(
      title: 'Developer log',
      subtitle: 'Newest first',
      otherwise: Paths.settings,
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            sliver: SliverToBoxAdapter(
              child: FilterRow(
                label: 'Show',
                options: [
                  for (final filter in _Filter.values)
                    ViewOption(filter, filter.label),
                ],
                value: _filter,
                onChanged: (filter) => setState(() => _filter = filter),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s4),
            sliver: shown.isEmpty
                ? const SliverToBoxAdapter(
                    child: EmptyCard(
                      title: 'Nothing here',
                      text: 'Nothing of this kind was logged.',
                    ),
                  )
                : DecoratedSliver(
                    decoration: BoxDecoration(
                      color: colors.card,
                      border: Border.all(color: colors.line),
                      borderRadius: Corners.card,
                      boxShadow: Shadows.card,
                    ),
                    sliver: SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      sliver: SliverList.separated(
                        itemCount: shown.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: colors.line),
                        itemBuilder: (_, index) => LogEntry(
                          shown[index],
                          key: ValueKey(shown[index].id),
                          time: _clockTime(shown[index].at),
                          onCopy: _copy,
                        ),
                      ),
                    ),
                  ),
          ),
          const SliverPadding(
            padding: pagePadding,
            sliver: SliverToBoxAdapter(
              child: QuietNote(
                'Passwords and keys are never written here. The steps inside a run are not kept '
                'yet, only how it started and ended.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "3:07:12 PM" by the phone's clock.
String _clockTime(DateTime moment) {
  final DateTime(:hour, :minute, :second) = moment.toLocal();
  String two(int number) => '$number'.padLeft(2, '0');
  final half = hour < 12 ? 'AM' : 'PM';
  return '${(hour + 11) % 12 + 1}:${two(minute)}:${two(second)} $half';
}
