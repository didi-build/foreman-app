import 'package:foreman_app/screens/chat_page.dart';
import 'package:foreman_app/screens/drafts.dart';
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

  void _openThread(String workId) => context.go(Paths.thread(workId));

  @override
  Widget build(BuildContext context) {
    final ChatScreen(:workspace, :conversationId, :client, :drafts) = widget;
    if (!workspace.conversations.containsKey(conversationId)) {
      return const MissingPage();
    }
    return ChatPage(
      workspace: workspace,
      conversationId: conversationId,
      draft: _draft,
      notice: conversationId == mainChat ? widget.notice : null,
      error: commandError,
      actions: WorkActions(
        build: (workId, version) => run(client.buildPlan(workId, version)),
        pickDesign: (workId, option) => run(client.pickDesign(workId, option)),
        openThread: _openThread,
        changePlan: _openThread,
        openPage: (page) => run(widget.openPage(page)),
      ),
      onDraftChanged: (text) => drafts.save(conversationId, text),
      onSend: (text) => run(client.sendMessage(conversationId, text)),
      onOpenMainChat: () => context.go(Paths.chat),
    );
  }
}
