import 'package:foreman_app/design/field_look.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/show_whole.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// One request: the question, why it waits for Didi, what the team suggests, and what each answer
/// does. Tapping an answer opens the rest of it in place, and only the button there sends it, so a
/// stray tap decides nothing. The team's long text stays folded.
class RequestCard extends StatefulWidget {
  const RequestCard(
    this.request, {
    required this.onSend,
    required this.onOpenPage,
    super.key,
  });

  final Request request;

  /// Whether the answer was taken. When not, it stays as Didi wrote it.
  final Future<bool> Function(Answer answer) onSend;
  final ValueChanged<Uri> onOpenPage;

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard>
    with AutomaticKeepAliveClientMixin {
  final _words = TextEditingController();

  /// The label of the answer that is open.
  String? _open;
  bool _sending = false;
  bool _sent = false;

  /// An answer Didi has begun outlives the card's scrolling out of sight.
  @override
  bool get wantKeepAlive => _open != null;

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  void _toggle(AnswerOption option) {
    setState(() => _open = _open == option.label ? null : option.label);
    updateKeepAlive();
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
    final RequestCard(:request, :onOpenPage) = widget;
    final Request(:suggestion, :options, :about, :link) = request;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s3,
      children: [
        _Asked(request),
        if (suggestion != null) _Suggestion(suggestion),
        if (_sent)
          Semantics(
            liveRegion: true,
            child: Text('Answer sent', style: context.text.labelLarge),
          )
        else
          for (final option in options)
            _Option(
              option,
              open: _open == option.label,
              words: _words,
              sending: _sending,
              onTap: () => _toggle(option),
              onSend: _send,
            ),
        if (link != null)
          OutlinedButton(
            onPressed: () => onOpenPage(link.page),
            child: Text(link.title),
          ),
        if (about.isNotEmpty) _About(request.readTitle, about),
      ],
    );
  }
}

/// Who asks, what, and why it waits for Didi.
class _Asked extends StatelessWidget {
  const _Asked(this.request);

  final Request request;

  @override
  Widget build(BuildContext context) {
    final Request(:persona, :question, :why) = request;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.s3,
        children: [
          PersonaAvatar(persona, size: PersonaAvatarSize.asking),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.s1,
              children: [
                Text(
                  question,
                  semanticsLabel: '${persona.displayName} asks: $question',
                  style: context.text.titleMedium!.copyWith(height: 1.25),
                ),
                if (why.isNotEmpty) Text(why),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: Corners.small,
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.s1,
          children: [
            Text(
              '${Persona.team.displayName} suggests',
              style: context.text.labelMedium!.copyWith(
                color: colors.textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(text),
          ],
        ),
      ),
    );
  }
}

/// One answer with what it does. Open, it has a field for Didi's words and the button that sends.
class _Option extends StatelessWidget {
  const _Option(
    this.option, {
    required this.open,
    required this.words,
    required this.sending,
    required this.onTap,
    required this.onSend,
  });

  final AnswerOption option;
  final bool open;
  final TextEditingController words;
  final bool sending;
  final VoidCallback onTap;
  final ValueChanged<Answer> onSend;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: Corners.small,
        border: Border.all(
          color: open ? colors.text : colors.control,
          width: open ? 2 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Tappable(
            onTap: onTap,
            expanded: open,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    option.label,
                    style: context.text.bodyLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    option.effect,
                    style: context.text.bodySmall!.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: Motion.quick,
            curve: Motion.ease,
            alignment: Alignment.topCenter,
            onEnd: () {
              if (open && context.mounted) showWhole(context);
            },
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: _buildRest(context),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _buildRest(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.s3,
    children: [
      Semantics(
        label: 'Your words',
        child: TextField(
          controller: words,
          minLines: 2,
          maxLines: 6,
          // The most that Foreman takes.
          maxLength: 8000,
          buildCounter: (
            _, {
            required currentLength,
            required isFocused,
            maxLength,
          }) => null,
          textCapitalization: TextCapitalization.sentences,
          style: context.text.bodyLarge,
          cursorColor: context.colors.text,
          decoration: fieldLook(
            context,
            hint: option.hint,
            hintLines: 3,
            corner: 14,
          ),
        ),
      ),
      ListenableBuilder(
        listenable: words,
        builder: (context, _) {
          final answer = option.answerWith(words.text);
          return FilledButton(
            onPressed: sending || answer == null ? null : () => onSend(answer),
            child: Text(sending ? 'Sending' : option.label),
          );
        },
      ),
    ],
  );
}

/// The team's long text, closed until Didi opens it.
class _About extends StatefulWidget {
  const _About(this.title, this.parts);

  final String title;
  final List<({String title, String text})> parts;

  @override
  State<_About> createState() => _AboutState();
}

class _AboutState extends State<_About> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.textMuted;
    final small = context.text.labelMedium!.copyWith(
      fontWeight: FontWeight.w700,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tappable(
          onTap: () => setState(() => _open = !_open),
          expanded: _open,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: touchTarget),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: small.copyWith(color: muted),
                  ),
                ),
                LineIcon(LineIcons.chevron, flipped: _open, color: muted),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: Motion.quick,
          curve: Motion.ease,
          alignment: Alignment.topCenter,
          child: _open
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.s1,
                  children: [
                    for (final (:title, :text) in widget.parts) ...[
                      Text(title, style: small),
                      Text(text),
                      const SizedBox(height: Space.s1),
                    ],
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
