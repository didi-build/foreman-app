import 'package:foreman_app/design/column_chart.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A titled card of rows, with a line between them.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.title, required this.rows, super.key});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s2,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.text.labelMedium!.copyWith(
              color: colors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: colors.card,
            border: Border.all(color: colors.line),
            borderRadius: Corners.card,
            boxShadow: Shadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0) Divider(height: 1, color: colors.line),
                row,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.hint, this.end, this.mark});

  final String label;
  final String? hint;
  final Widget? end;

  /// Its colour in a chart, if it has a line there.
  final Color? mark;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(
        builder: (context, row) => Row(
          spacing: 14,
          children: [
            if (mark case final mark?) ColourMark(mark),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.text.bodyLarge),
                  if (hint case final hint?)
                    Text(
                      hint,
                      style: context.text.bodySmall!.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (end case final end?)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: row.maxWidth * 0.48),
                child: end,
              ),
          ],
        ),
      ),
    );
  }
}

/// Something Didi can read but not change here.
class ValueRow extends StatelessWidget {
  const ValueRow(this.label, this.value, {this.hint, this.mark, super.key});

  final String label;
  final String value;
  final String? hint;

  /// Its colour in the chart above, if it has a line there.
  final Color? mark;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: _Row(
        label: label,
        hint: hint,
        mark: mark,
        end: value.isEmpty
            ? null
            : Text(
                value,
                textAlign: TextAlign.end,
                style: context.text.bodyLarge!.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
      ),
    );
  }
}

class SwitchRow extends StatelessWidget {
  const SwitchRow(
    this.label, {
    required this.on,
    required this.onChanged,
    this.hint,
    super.key,
  });

  final String label;
  final String? hint;
  final bool on;

  /// Null when it cannot be changed now.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final SwitchRow(:onChanged) = this;
    return MergeSemantics(
      // The whole row takes the tap. The switch itself is what a keyboard and a screen reader use.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onChanged == null ? null : () => onChanged(!on),
        child: _Row(
          label: label,
          hint: hint,
          end: Opacity(
            opacity: onChanged == null ? 0.6 : 1,
            child: Switch(value: on, onChanged: onChanged),
          ),
        ),
      ),
    );
  }
}

/// One of a few values, chosen from a short list that opens on the row.
class SelectRow<T> extends StatelessWidget {
  const SelectRow(
    this.label, {
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint,
    super.key,
  });

  final String label;
  final String? hint;
  final List<({T value, String label})> options;

  /// Null when nothing is chosen.
  final T? value;
  final ValueChanged<T> onChanged;

  String get _chosen =>
      options.where((option) => option.value == value).firstOrNull?.label ??
      'Not set';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _Row(
      label: label,
      hint: hint,
      end: MenuAnchor(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colors.floating),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: Corners.small,
              side: BorderSide(color: colors.line),
            ),
          ),
        ),
        menuChildren: [
          for (final option in options)
            MenuItemButton(
              onPressed: () => onChanged(option.value),
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size(160, 48)),
              ),
              child: Text(
                option.label,
                style: option.value == value
                    ? context.text.labelLarge
                    : context.text.bodyLarge,
              ),
            ),
        ],
        builder: (context, menu, _) => Tappable(
          onTap: menu.isOpen ? menu.close : menu.open,
          label: '$label, $_chosen',
          hint: 'Change',
          color: colors.page,
          corners: const BorderRadius.all(Radius.circular(12)),
          border: BorderSide(color: colors.control, width: 1.5),
          child: Container(
            constraints: const BoxConstraints(minHeight: touchTarget),
            padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.s1,
              children: [
                Flexible(child: Text(_chosen, style: context.text.labelMedium)),
                LineIcon(LineIcons.chevron, color: colors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Something with one thing to do about it.
class ActionRow extends StatelessWidget {
  const ActionRow(
    this.label, {
    required this.action,
    required this.onAction,
    this.hint,
    super.key,
  });

  final String label;
  final String? hint;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return _Row(
      label: label,
      hint: hint,
      end: OutlinedButton(
        onPressed: onAction,
        child: Text(action, semanticsLabel: '$action $label'),
      ),
    );
  }
}

/// Opens another page.
class LinkRow extends StatelessWidget {
  const LinkRow(this.label, {required this.onOpen, this.hint, super.key});

  final String label;
  final String? hint;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onOpen,
      child: _Row(
        label: label,
        hint: hint,
        end: LineIcon(LineIcons.forward, color: context.colors.textMuted),
      ),
    );
  }
}
