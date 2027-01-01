import 'package:foreman_app/design/composer.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/needs_bar.dart';
import 'package:foreman_app/design/page_header.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/pills.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/design/work_card.dart';
import 'package:foreman_app/screens/app_menu.dart';
import 'package:foreman_app/screens/app_page.dart';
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
    required this.needsActions,
    required this.onCreateProject,
    required this.onPickDrawing,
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

  /// For the bar with what needs Didi, over the main chat.
  final WorkActions needsActions;
  final Future<bool> Function(String messageId) onCreateProject;

  /// Sends the choices on a message's drawing, and says whether they were taken.
  final Future<bool> Function(String messageId, List<int> choices)
  onPickDrawing;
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
    final needs = inMainChat ? needingDidi(workspace) : const <Work>[];
    return AppPage(
      menu: widget.menu,
      body: Column(
        children: [
          _ChatHeader(
            workspace: workspace,
            conversationId: conversationId,
            onLeaveThread: widget.onLeaveThread,
          ),
          Expanded(
            // What needs Didi and the suggestions float over the messages.
            child: Stack(
              children: [
                Positioned.fill(
                  child: MessageLog(
                    workspace: workspace,
                    conversationId: conversationId,
                    notice: widget.notice,
                    belowNeeds: needs.isNotEmpty,
                    actions: inMainChat
                        ? actions
                        : actions.changingPlanWith(_messageBox.requestFocus),
                    onCreateProject: widget.onCreateProject,
                    onPickDrawing: widget.onPickDrawing,
                    // A card changes by talking about it.
                    onChangeProject: _messageBox.requestFocus,
                    onSay: widget.onSend,
                    onTryAgain: widget.onTryAgain,
                    onLoadOlder: widget.onLoadOlder,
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
                if (needs.isNotEmpty)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: NeedsBar(
                        waiting: everyoneWaiting(workspace),
                        works: [
                          for (final Work(:id) in needs)
                            WorkCardFor(
                              id,
                              key: ValueKey(id),
                              workspace: workspace,
                              actions: widget.needsActions,
                              look: WorkCardLook.row,
                            ),
                        ],
                      ),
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
        start: openMenu(context, workspace),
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
