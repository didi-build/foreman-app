import 'package:foreman_app/design/composer.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/page_header.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/pills.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/error_line.dart';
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
    required this.onTryAgain,
    required this.onLoadOlder,
    required this.onLeaveThread,
    this.menu,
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
  final VoidCallback onTryAgain;
  final VoidCallback onLoadOlder;
  final VoidCallback onLeaveThread;

  /// Opens from the side of the main chat.
  final Widget? menu;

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
      drawer: widget.menu,
      drawerScrimColor: ForemanColors.scrim,
      body: Column(
        children: [
          _ChatHeader(
            workspace: workspace,
            conversationId: conversationId,
            onLeaveThread: widget.onLeaveThread,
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
                    onTryAgain: widget.onTryAgain,
                    onLoadOlder: widget.onLoadOlder,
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
          if (!workspace.conversations[conversationId]!.takesMessages)
            const _NoMessagesLine()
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
    required this.onLeaveThread,
  });

  final Workspace workspace;
  final String conversationId;
  final VoidCallback onLeaveThread;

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
        hasEdge: false,
        start: HeaderAction(
          icon: LineIcons.menu,
          label: 'Menu',
          count: needingDidi(workspace).length,
          onTap: Scaffold.of(context).openDrawer,
        ),
        subtitle: _mainSubtitle,
        face: const PersonaAvatar(Persona.foreman),
      );
    }
    final project = projectName(workspace, work.projectId);
    final team = work.team.isEmpty ? '' : ', with ${listNames(work.team)}';
    return PageHeader(
      title: work.title,
      hasEdge: false,
      subtitle: '$project$team',
      start: HeaderAction(
        icon: LineIcons.back,
        label: 'Back',
        count: needingDidi(workspace)
            .where((other) => other.id != work.id)
            .length,
        onTap: onLeaveThread,
      ),
      aside: PersonaStack(work.team, edge: context.colors.page),
    );
  }
}

class _NoMessagesLine extends StatelessWidget {
  const _NoMessagesLine();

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
        'This was planned outside the app, so it has no chat. Ask about it in the main chat.',
        textAlign: TextAlign.center,
        style: context.text.bodySmall!.copyWith(
          color: context.colors.textMuted,
        ),
      ),
    );
  }
}
