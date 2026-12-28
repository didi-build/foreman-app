import 'package:foreman_app/design/field_look.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/said.dart';
import 'package:foreman_app/design/show_whole.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// One request, with what it is about and Didi's answer. Picking an answer opens the rest of it in
/// place, and only the button there sends it, so a stray tap decides nothing.
class RequestCard extends StatefulWidget {
  const RequestCard(
    this.request, {
    required this.form,
    required this.onSend,
    required this.onOpenPage,
    super.key,
  });

  final Request request;
  final AnswerForm form;

  /// Whether the answer was taken. When not, it stays as Didi wrote it.
  final Future<bool> Function(Answer answer) onSend;
  final ValueChanged<Uri> onOpenPage;

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard>
    with AutomaticKeepAliveClientMixin {
  final _words = TextEditingController();
  final _picked = <String>{};

  /// What opens once an answer is picked.
  final _rest = GlobalKey();
  AnswerChoice? _choice;
  bool _sending = false;
  bool _sent = false;

  /// An answer Didi has begun outlives the card's scrolling out of sight.
  @override
  bool get wantKeepAlive => _choice != null;

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  void _choose(AnswerChoice choice) {
    setState(() {
      _choice = choice;
      // Approve picks one option, the others any number.
      if (choice == AnswerChoice.approve && _picked.length > 1) _picked.clear();
    });
    updateKeepAlive();
  }

  void _pick(String option) => setState(() {
    if (_picked.remove(option)) return;
    if (_choice == AnswerChoice.approve) _picked.clear();
    _picked.add(option);
  });

  void _showRest() {
    if (_rest.currentContext case final rest?) showWhole(rest);
  }

  Future<void> _send(Answer answer) async {
    setState(() => _sending = true);
    final taken = await widget.onSend(answer);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = taken;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final RequestCard(:request, :form, :onOpenPage) = widget;
    final Request(:persona, :text, :about, :link) = request;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Said(persona, text),
        if (about.isNotEmpty) _About(about),
        if (link != null)
          OutlinedButton(
            onPressed: () => onOpenPage(link.page),
            child: Text(link.title),
          ),
        if (_sent)
          Semantics(
            liveRegion: true,
            child: Text('Answer sent', style: context.text.labelLarge),
          )
        else ...[
          _Pills(
            options: [for (final choice in AnswerChoice.values) choice.label],
            selected: {?_choice?.label},
            onTap: (label) => _choose(
              AnswerChoice.values.firstWhere((choice) => choice.label == label),
            ),
          ),
          AnimatedSize(
            duration: Motion.quick,
            curve: Motion.ease,
            alignment: Alignment.topCenter,
            onEnd: _showRest,
            child: switch (_choice) {
              null => const SizedBox(width: double.infinity),
              final choice => _buildRest(form, choice),
            },
          ),
        ],
      ],
    );
  }

  Widget _buildRest(AnswerForm form, AnswerChoice choice) {
    final muted = context.text.bodySmall!.copyWith(
      color: context.colors.textMuted,
    );
    return Column(
      key: _rest,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (form.options.isNotEmpty) ...[
          Text(
            choice == AnswerChoice.approve
                ? 'Which one?'
                : 'Which ones do you mean? You can leave this empty.',
            style: muted,
          ),
          _Pills(options: form.options, selected: _picked, onTap: _pick),
        ],
        Semantics(
          label: 'Your words',
          child: TextField(
            controller: _words,
            minLines: 2,
            maxLines: 6,
            // The most that Foreman takes.
            maxLength: 8000,
            buildCounter: (
              _, {
              required currentLength,
              required isFocused,
              required maxLength,
            }) => null,
            textCapitalization: TextCapitalization.sentences,
            style: context.text.bodyLarge,
            cursorColor: context.colors.text,
            decoration: fieldLook(
              context,
              hint: _hint(form, choice),
              hintLines: 2,
              corner: 14,
            ),
          ),
        ),
        ListenableBuilder(
          listenable: _words,
          builder: (context, _) {
            final answer = Answer(
              choice,
              options: [
                for (final option in form.options)
                  if (_picked.contains(option)) option,
              ],
              words: _words.text,
            );
            final ready = !_sending && form.takes(answer);
            return FilledButton(
              onPressed: ready ? () => _send(answer) : null,
              child: Text(_sending ? 'Sending' : 'Send answer'),
            );
          },
        ),
      ],
    );
  }

  static String _hint(AnswerForm form, AnswerChoice choice) => switch (choice) {
    AnswerChoice.approve when form.needsWords(choice) => 'Say what you decided',
    AnswerChoice.approve => 'Add a note, if you like',
    AnswerChoice.requestChanges => 'Say what to change',
    AnswerChoice.reject => 'Say why',
  };
}

extension on AnswerChoice {
  String get label => switch (this) {
    AnswerChoice.approve => 'Approve',
    AnswerChoice.requestChanges => 'Request changes',
    AnswerChoice.reject => 'Reject',
  };
}

/// Pills that stay picked.
class _Pills extends StatelessWidget {
  const _Pills({
    required this.options,
    required this.selected,
    required this.onTap,
  });

  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final option in options)
          Tappable(
            onTap: () => onTap(option),
            selected: selected.contains(option),
            corners: Corners.pill,
            color: selected.contains(option) ? colors.action : colors.page,
            border: BorderSide(
              color: selected.contains(option) ? colors.action : colors.control,
              width: 1.5,
            ),
            child: Container(
              constraints: const BoxConstraints(minHeight: touchTarget),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              child: Text(
                option,
                style: context.text.labelMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected.contains(option) ? colors.onAction : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// What to read before answering, closed until Didi opens it.
class _About extends StatefulWidget {
  const _About(this.parts);

  final List<({String title, String text})> parts;

  @override
  State<_About> createState() => _AboutState();
}

class _AboutState extends State<_About> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final small = context.text.labelMedium!.copyWith(
      fontWeight: FontWeight.w700,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tappable(
          onTap: () => setState(() => _open = !_open),
          expanded: _open,
          color: colors.soft,
          child: Container(
            constraints: const BoxConstraints(minHeight: touchTarget),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(_open ? 'Hide' : 'Read first', style: small),
                ),
                LineIcon(
                  LineIcons.chevron,
                  flipped: _open,
                  color: colors.textMuted,
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: Motion.quick,
          curve: Motion.ease,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Space.s1,
                    children: [
                      for (final (:title, :text) in widget.parts) ...[
                        Text(title, style: small),
                        Text(text),
                        const SizedBox(height: Space.s1),
                      ],
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
