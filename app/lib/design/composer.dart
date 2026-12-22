import 'package:flutter/services.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Where Didi writes. Enter sends, Shift and Enter starts a new line.
class Composer extends StatefulWidget {
  const Composer({
    required this.placeholder,
    required this.initialText,
    required this.onChanged,
    required this.onSend,
    this.focusNode,
    super.key,
  });

  final String placeholder;

  /// What Didi had written and not sent.
  final String initialText;
  final ValueChanged<String> onChanged;

  /// Whether the message was taken. When not, it comes back into the box.
  final Future<bool> Function(String text) onSend;

  /// Lets a screen move the cursor here, for "Change" on a plan.
  final FocusNode? focusNode;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  late final _text = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _text.text.trim();
    if (message.isEmpty) return;
    _write('');
    final taken = await widget.onSend(message);
    if (!taken && mounted && _text.text.isEmpty) _write(message);
  }

  void _write(String text) {
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onChanged(text);
  }

  /// A real keyboard: the one on the phone's screen sends through the text field itself.
  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    final sends =
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.enter &&
        !HardwareKeyboard.instance.isShiftPressed &&
        _text.value.composing.isCollapsed;
    if (!sends) return KeyEventResult.ignored;
    _send();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder edge(Color color, double width) => OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      borderSide: BorderSide(color: color, width: width),
    );
    return TextFieldTapRegion(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.s3, 0, Space.s3, Space.s3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: Space.s2,
          children: [
            Expanded(
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: _onKey,
                child: Semantics(
                  label: 'Message',
                  child: TextField(
                    controller: _text,
                    focusNode: widget.focusNode,
                    minLines: 1,
                    maxLines: 5,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.send,
                    textCapitalization: TextCapitalization.sentences,
                    style: context.text.bodyLarge,
                    cursorColor: colors.text,
                    onChanged: widget.onChanged,
                    // Sends without letting go of the keyboard.
                    onEditingComplete: _send,
                    decoration: InputDecoration(
                      hintText: widget.placeholder,
                      hintMaxLines: 1,
                      hintStyle: context.text.bodyLarge!.copyWith(
                        color: colors.textMuted,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: Space.s4,
                        vertical: Space.s3,
                      ),
                      enabledBorder: edge(colors.control, 1.5),
                      focusedBorder: edge(colors.text, 2),
                    ),
                  ),
                ),
              ),
            ),
            ListenableBuilder(
              listenable: _text,
              builder: (context, _) {
                final empty = _text.text.trim().isEmpty;
                return IconButton.filled(
                  onPressed: empty ? null : _send,
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(48),
                    backgroundColor: colors.action,
                    disabledBackgroundColor: colors.action,
                  ),
                  icon: Semantics(
                    label: 'Send',
                    child: LineIcon(LineIcons.send, color: colors.onAction),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
