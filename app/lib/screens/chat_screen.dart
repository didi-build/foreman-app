import 'package:foreman_app/screens/app_menu.dart';
import 'package:foreman_app/screens/chat_page.dart';
import 'package:foreman_app/screens/drafts.dart';
import 'package:foreman_app/screens/go_back.dart';
import 'package:foreman_app/screens/missing_page.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/screens/work_actions.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Connects a chat's page to the client and to the other screens.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    required this.workspace,
    required this.conversationId,
    required this.client,
    required this.drafts,
    required this.openPage,
    this.notice,
    super.key,
  });

  final Workspace workspace;
  final String conversationId;
  final ForemanClient client;
  final Drafts drafts;
  final Future<void> Function(Uri page) openPage;
  final String? notice;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with RunsCommands {
  late final _draft = widget.drafts.of(widget.conversationId);

  @override
  Widget build(BuildContext context) {
    final ChatScreen(:workspace, :conversationId, :client, :drafts) = widget;
    final isThere =
        conversationId == mainChat ||
        workspace.works.any((work) => work.id == conversationId);
    // The thread of an archived project has a conversation and no work.
    if (!isThere || !workspace.conversations.containsKey(conversationId)) {
      return const MissingPage();
    }
    final actions = WorkActions.through(
      client,
      run: run,
      openPage: widget.openPage,
      openThread: (workId) => context.go(Paths.thread(workId)),
    );
    return ChatPage(
      workspace: workspace,
      conversationId: conversationId,
      draft: _draft,
      notice: conversationId == mainChat ? widget.notice : null,
      error: commandError,
      actions: actions,
      needsActions: actions.offeringUndo(context, client),
      onCreateProject: (messageId) => run(client.createProject(messageId)),
      onPickDrawing: (messageId, choices) =>
          run(client.pickDrawing(conversationId, messageId, choices)),
      onDraftChanged: (text) => drafts.save(conversationId, text),
      onSend: (text) => run(client.sendMessage(conversationId, text)),
      onTryAgain: () => run(client.tryAgain(conversationId)),
      onLoadOlder: () => run(client.loadOlder(conversationId)),
      onLeaveThread: () => goBack(context),
      menu: conversationId == mainChat ? AppMenu(workspace) : null,
    );
  }
}
