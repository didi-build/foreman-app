import 'package:foreman_app/design/composer.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/page_header.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/pills.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/message_log.dart';
import 'package:foreman_app/screens/work_actions.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/suggestions.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/work.dart';
import 'package:material_ui/material_ui.dart';

/// The main chat, or one idea's thread.
class ChatPage extends StatefulWidget {
  const ChatPage({
    required this.workspace,
    required this.conversationId,
    required this.draft,
    required this.actions,
    required this.onDraftChanged,
    required this.onSend,
    required this.onOpenMainChat,
    this.notice,
    this.error,
    super.key,
  });

  final Workspace workspace;

  /// [mainChat], or the work whose thread this is.
  final String conversationId;

  /// What Didi had written here and not sent.
  final String draft;

  /// A quiet line above the first message.
  final String? notice;
  final String? error;
  final WorkActions actions;
  final ValueChanged<String> onDraftChanged;

  /// Whether the message was taken.
  final Future<bool> Function(String text) onSend;
  final VoidCallback onOpenMainChat;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _messageBox = FocusNode();

  @override
  void dispose() {
    _messageBox.dispose();
    super.dispose();
  }

  void _take(Suggestion suggestion) => switch (suggestion) {
    SaySuggestion(:final label) => widget.onSend(label),
    OpenSuggestion(:final workId) => widget.actions.openThread(workId),
    BuildSuggestion(:final workId, :final planVersion) => widget.actions.build(
      workId,
      planVersion,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final ChatPage(:workspace, :conversationId, :actions, :error) = widget;
    final inMainChat = conversationId == mainChat;
    final threads = inMainChat ? _openThreads(workspace) : const <Work>[];
    return Scaffold(
      body: Column(
        children: [
          _ChatHeader(
            workspace: workspace,
            conversationId: conversationId,
            onOpenMainChat: widget.onOpenMainChat,
          ),
          Expanded(
            // The threads and the suggestions float over the messages.
            child: Stack(
              children: [
                Positioned.fill(
                  child: MessageLog(
                    workspace: workspace,
                    conversationId: conversationId,
                    notice: widget.notice,
                    belowThreads: threads.isNotEmpty,
                    actions: inMainChat
                        ? actions
                        : actions.changingPlanWith(_messageBox.requestFocus),
                    onSay: widget.onSend,
                  ),
                ),
                if (threads.isNotEmpty)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: FloatingPills(
                      label: 'Open threads',
                      pills: [
                        for (final work in threads)
                          ThreadPill(
                            title: work.title,
                            team: work.team,
                            needsDidi: work.need != null,
                            onTap: () => actions.openThread(work.id),
                          ),
                      ],
                    ),
                  ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: FloatingPills(
                    label: 'Suggestions',
                    pills: [
                      for (final suggestion in suggestionsFor(
                        workspace,
                        conversationId,
                      ))
                        SuggestionPill(
                          label: suggestion.label,
                          accessibleLabel: suggestion.accessibleLabel,
                          onTap: () => _take(suggestion),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (error != null) ErrorLine(error),
          if (workspace.readOnly)
            const _ReadOnlyLine()
          else
            Composer(
              focusNode: _messageBox,
              placeholder: inMainChat ? 'Message Foreman' : 'Message the group',
              initialText: widget.draft,
              onChanged: widget.onDraftChanged,
              onSend: widget.onSend,
            ),
        ],
      ),
    );
  }
}

/// What needs Didi first, each group in the workspace's own order.
List<Work> _openThreads(Workspace workspace) {
  final open = workspace.works.where((work) => work.stage != WorkStage.done);
  return [
    ...open.where((work) => work.need != null),
    ...open.where((work) => work.need == null),
  ];
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.workspace,
    required this.conversationId,
    required this.onOpenMainChat,
  });

  final Workspace workspace;
  final String conversationId;
  final VoidCallback onOpenMainChat;

  String get _mainSubtitle {
    if (workspace.settings.paused) return 'Everything is paused';
    final waiting = needingDidi(workspace).length;
    final building = '${beingBuilt(workspace).length} building';
    return waiting == 0 ? building : '$building, $waiting waiting for you';
  }

  @override
  Widget build(BuildContext context) {
    final work = workspace.works
        .where((work) => work.id == conversationId)
        .firstOrNull;
    if (work == null) {
      return PageHeader(
        title: 'Foreman',
        subtitle: _mainSubtitle,
        face: const PersonaAvatar(Persona.foreman),
      );
    }
    final project = projectName(workspace, work.projectId);
    final team = work.team.isEmpty ? '' : ', with ${listNames(work.team)}';
    return PageHeader(
      title: work.title,
      subtitle: '$project$team',
      start: HeaderAction(
        icon: LineIcons.back,
        label: 'Back to the main chat',
        count: needingDidi(workspace)
            .where((other) => other.id != work.id)
            .length,
        onTap: onOpenMainChat,
      ),
      aside: PersonaStack(work.team, edge: context.colors.page),
    );
  }
}

/// Why Didi's last tap did nothing.
class ErrorLine extends StatelessWidget {
  const ErrorLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.s4,
          vertical: Space.s2,
        ),
        child: Text(
          text,
          style: context.text.labelLarge!.copyWith(
            color: context.colors.problem,
          ),
        ),
      ),
    );
  }
}

class _ReadOnlyLine extends StatelessWidget {
  const _ReadOnlyLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.s4,
        vertical: Space.s3,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.line)),
      ),
      child: Text(
        'You can look at your real work here. Chatting with the team comes next.',
        textAlign: TextAlign.center,
        style: context.text.bodySmall!.copyWith(
          color: context.colors.textMuted,
        ),
      ),
    );
  }
}
