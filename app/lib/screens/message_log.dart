import 'package:foreman_app/design/choice_list.dart';
import 'package:foreman_app/design/cost_card.dart';
import 'package:foreman_app/design/drawing_card.dart';
import 'package:foreman_app/design/message_bubble.dart';
import 'package:foreman_app/design/new_project_card.dart';
import 'package:foreman_app/design/pills.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/drawing_picture.dart';
import 'package:foreman_app/screens/work_actions.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// The messages of one conversation, newest at the end and in view.
///
/// The list runs from the end upwards, so it opens at the newest message at once, however long
/// the chat is, and a card that grows at the end stays in view.
class MessageLog extends StatefulWidget {
  const MessageLog({
    required this.workspace,
    required this.conversationId,
    required this.actions,
    required this.onCreateProject,
    required this.onPickDrawing,
    required this.onChangeProject,
    required this.onSay,
    required this.onTryAgain,
    required this.onLoadOlder,
    required this.belowNeeds,
    this.notice,
    super.key,
  });

  final Workspace workspace;
  final String conversationId;
  final WorkActions actions;

  /// Creates the project on a message's card, and says whether the tap was taken.
  final Future<bool> Function(String messageId) onCreateProject;

  /// Sends the choices on a message's drawing, and says whether they were taken.
  final Future<bool> Function(String messageId, List<int> choices)
  onPickDrawing;
  final VoidCallback onChangeProject;
  final ValueChanged<String> onSay;
  final VoidCallback onTryAgain;
  final VoidCallback onLoadOlder;

  /// Whether what needs Didi floats over the top.
  final bool belowNeeds;
  final String? notice;

  @override
  State<MessageLog> createState() => _MessageLogState();
}

class _MessageLogState extends State<MessageLog> {
  static const _typingKey = 'typing';
  static const _olderKey = 'older';

  final _scroll = ScrollController();

  /// What was here already, so only what arrives later slides in.
  late final _shown = {
    for (final message in _conversation.messages) message.id,
  };

  Conversation get _conversation => _conversationOf(widget);

  static Conversation _conversationOf(MessageLog log) =>
      log.workspace.conversations[log.conversationId] ?? const Conversation([]);

  /// A new message always comes into view, wherever Didi was reading.
  @override
  void didUpdateWidget(MessageLog oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = _conversationOf(oldWidget);
    final arrived =
        _conversation.messages.lastOrNull?.id !=
            before.messages.lastOrNull?.id ||
        (_conversation.typing != null && before.typing == null);
    if (!arrived) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients || _scroll.offset == 0) return;
      _scroll.animateTo(0, duration: Motion.quick, curve: Motion.ease);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Conversation(:typing, :hasOlder) = _conversation;
    final messages = _conversation.messages.where(_showsSomething).toList();
    final notice = widget.notice;
    // From the end upwards.
    final rows = [
      if (typing != null)
        _Row(
          _typingKey,
          PersonaBubble(
            typing,
            isTyping: true,
            startsRun: _speakerOf(messages.lastOrNull) != typing,
          ),
        ),
      for (var index = messages.length - 1; index >= 0; index--)
        _Row(messages[index].id, _bubble(messages, index, typing)),
      if (hasOlder)
        _Row(
          _olderKey,
          Center(
            child: TextButton(
              onPressed: widget.onLoadOlder,
              child: const Text('Show earlier messages'),
            ),
          ),
        ),
      if (notice != null) _Row('notice', QuietNote(notice)),
    ];
    final indexes = {for (final (index, row) in rows.indexed) row.id: index};
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.conversationId == mainChat ? 'Main chat' : 'Thread',
      child: SelectionArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ListView.builder(
            // A short chat starts at the top.
            shrinkWrap: true,
            controller: _scroll,
            reverse: true,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              Space.s3,
              widget.belowNeeds ? FloatingPills.height : Space.s3,
              Space.s3,
              FloatingPills.height + Space.s2,
            ),
            itemCount: rows.length,
            findChildIndexCallback: (key) =>
                indexes[(key as ValueKey<String>).value],
            itemBuilder: (context, index) {
              final row = rows[index];
              return _Entrance(
                key: ValueKey(row.id),
                // Every later time this one is built, it is already here.
                isNew: _shown.add(row.id) && row.id != 'notice',
                child: row.child,
              );
            },
          ),
        ),
      ),
    );
  }

  /// A message that is only the card of a piece of work goes away with that work. Its bubble would
  /// be empty, with the persona's face beside nothing.
  bool _showsSomething(Message message) => switch (message) {
    PersonaMessage(
      text: null,
      choices: null,
      card: WorkCardRef(:final workId),
    ) =>
      widget.workspace.works.any((work) => work.id == workId),
    _ => true,
  };

  Widget _bubble(List<Message> messages, int index, Persona? typing) {
    final message = messages[index];
    final startsRun =
        index == 0 || _speakerOf(messages[index - 1]) != _speakerOf(message);
    switch (message) {
      case JoinedMessage(:final persona, :final reason):
        return JoinedLine(persona, reason);
      case DidiMessage(:final text, :final isOnItsWay):
        final bubble = DidiBubble(text, startsRun: startsRun);
        return isOnItsWay ? Opacity(opacity: 0.6, child: bubble) : bubble;
      case FailedMessage(:final failure):
        return _FailedLine(failure, onTryAgain: widget.onTryAgain);
      case PersonaMessage(:final persona, :final text):
        final isLast = index == messages.length - 1;
        final next = isLast ? typing : _speakerOf(messages[index + 1]);
        final bubble = PersonaBubble(
          persona,
          text: text,
          startsRun: startsRun,
          endsRun: next != persona,
          below: [
            ?_choices(message),
            ?_card(message, isOutdated: _hasNewerPlan(messages, index)),
          ],
        );
        return switch (message.card) {
          // As wide as the chat, so the picture is close to a phone's real size.
          final Drawing drawing when !drawing.isReplaced => Column(
            spacing: Space.s2,
            children: [bubble, _drawing(message.id, drawing)],
          ),
          _ => bubble,
        };
    }
  }

  Widget _drawing(String messageId, Drawing drawing) => DrawingCard(
    drawing,
    picture: (choices, label) => DrawingPicture(
      conversationId: widget.conversationId,
      messageId: messageId,
      choices: choices,
      label: label,
    ),
    onPick: (choices) => widget.onPickDrawing(messageId, choices),
  );

  Widget? _choices(PersonaMessage message) => switch (message.choices) {
    null || Choices(answered: true) => null,
    Choices(sketched: true, :final options) => DesignOptions(
      options,
      onPick: widget.onSay,
    ),
    Choices(:final options, :final recommended) => ChoiceList(
      options,
      recommended: recommended,
      onChoose: widget.onSay,
    ),
  };

  Widget? _card(PersonaMessage message, {required bool isOutdated}) {
    final MessageLog(:workspace, :conversationId, :actions) = widget;
    return switch (message.card) {
      null => null,
      _ when isOutdated => const _Outdated('Plan updated below'),
      NewProject(state: NewProjectState.replaced) => const _Outdated(
        'Project updated below',
      ),
      Drawing(isReplaced: true) => const _Outdated('Drawing updated below'),
      Drawing() => null,
      final NewProject project => NewProjectCard(
        project,
        proposedBy: message.persona,
        isPaused: workspace.settings.paused,
        onCreate: () => widget.onCreateProject(message.id),
        onChange: widget.onChangeProject,
      ),
      WorkCardRef(:final workId) => WorkCardFor(
        workId,
        workspace: workspace,
        actions: actions,
        inOwnThread: workId == conversationId,
      ),
      CostCardRef() => CostCard(
        costs: workspace.costs,
        projects: workspace.projectsWithCosts,
      ),
    };
  }

  /// Only the newest card of a plan shows in its thread, so an old one never offers "Build it".
  bool _hasNewerPlan(List<Message> messages, int index) {
    bool showsOwnPlan(Message message) => switch (message) {
      PersonaMessage(card: WorkCardRef(:final workId)) =>
        workId == widget.conversationId,
      _ => false,
    };
    return showsOwnPlan(messages[index]) &&
        messages.skip(index + 1).any(showsOwnPlan);
  }
}

class _Row {
  const _Row(this.id, this.child);

  final String id;
  final Widget child;
}

/// In place of a card that a newer one below replaced.
class _Outdated extends StatelessWidget {
  const _Outdated(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.text.bodySmall!.copyWith(color: context.colors.textMuted),
  );
}

/// Who says a message: a persona, `'didi'`, or nobody for "joined" lines.
Object? _speakerOf(Message? message) => switch (message) {
  PersonaMessage(:final persona) => persona,
  DidiMessage() => 'didi',
  JoinedMessage() || FailedMessage() || null => null,
};

/// Why there is no answer, and a way to ask again.
class _FailedLine extends StatelessWidget {
  const _FailedLine(this.failure, {required this.onTryAgain});

  final AnswerFailure failure;
  final VoidCallback onTryAgain;

  String get _text => switch (failure) {
    AnswerFailure.unreachable => 'The team could not be reached.',
    AnswerFailure.refused => 'The model refused to answer this.',
    AnswerFailure.noModel => 'The chat has no working model key yet.',
    AnswerFailure.unusable => 'The answer made no sense, so it is not shown.',
    AnswerFailure.tooLong =>
      'This thread is too long to go on. Start a new one from the main chat.',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s2),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Space.s2,
        children: [
          Text(
            _text,
            style: context.text.bodySmall!.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          if (failure != AnswerFailure.tooLong)
            TextButton(onPressed: onTryAgain, child: const Text('Try again')),
        ],
      ),
    );
  }
}

/// Lets a message that just arrived rise into place.
class _Entrance extends StatefulWidget {
  const _Entrance({required this.isNew, required this.child, super.key});

  final bool isNew;
  final Widget child;

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance>
    with SingleTickerProviderStateMixin {
  late final _arrival = AnimationController(
    vsync: this,
    duration: Motion.quick,
    value: widget.isNew ? 0 : 1,
  );
  late final _eased = CurvedAnimation(parent: _arrival, curve: Motion.ease);

  @override
  void initState() {
    super.initState();
    if (widget.isNew) _arrival.forward();
  }

  @override
  void dispose() {
    _eased.dispose();
    _arrival.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _eased,
      child: AnimatedBuilder(
        animation: _eased,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, 12 * (1 - _eased.value)),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
