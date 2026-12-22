import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/standing_answers.dart';
import 'package:foreman_app/workspace/types.dart';

typedef _Sending = ({String conversationId, DidiMessage message});

/// What the app knows of the conversations beyond the newest messages, which are all the service
/// sends: older ones Didi asked for, and what Didi just sent.
class ChatHistory {
  final _known = <String, Conversation>{};
  final _sending = <_Sending>[];

  /// Joins the newest messages of each conversation to the earlier ones that are here already.
  void take(Workspace sent) {
    for (final MapEntry(key: id, value: newest) in sent.conversations.entries) {
      final known = _known[id];
      _known[id] = known == null ? newest : _joined(known, newest);
    }
    final arrived = {
      for (final conversation in _known.values)
        for (final message in conversation.messages) message.id,
    };
    _sending.removeWhere((sending) => arrived.contains(sending.message.id));
  }

  static Conversation _joined(Conversation known, Conversation newest) {
    final first = newest.messages.firstOrNull?.id;
    final overlap = known.messages.indexWhere((message) => message.id == first);
    // Nothing earlier is here, or so much is new that some in between is missing.
    if (overlap <= 0) return newest;
    return Conversation(
      [...known.messages.take(overlap), ...newest.messages],
      hasOlder: known.hasOlder,
      typing: newest.typing,
      takesMessages: newest.takesMessages,
    );
  }

  /// The first message that is here, which the service needs to find the ones before it.
  String? firstOf(String conversationId) =>
      _known[conversationId]?.messages.firstOrNull?.id;

  void addOlder(
    String conversationId,
    ({List<Message> messages, bool hasOlder}) page,
  ) {
    final known = _known[conversationId];
    if (known == null) return;
    _known[conversationId] = Conversation(
      [...page.messages, ...known.messages],
      hasOlder: page.hasOlder,
      typing: known.typing,
      takesMessages: known.takesMessages,
    );
  }

  void startSending(String conversationId, String id, String text) =>
      _sending.add((
        conversationId: conversationId,
        message: DidiMessage(id, text, isOnItsWay: true),
      ));

  void stopSending(String id) =>
      _sending.removeWhere((sending) => sending.message.id == id);

  void forget() {
    _known.clear();
    _sending.clear();
  }

  /// [sent] with everything that is known of its conversations.
  Workspace addTo(Workspace sent) => sent.copyWith(
    conversations: {
      for (final id in sent.conversations.keys)
        id: _shown(sent, id, _known[id]!),
    },
  );

  Conversation _shown(Workspace sent, String id, Conversation known) {
    final card = _planCard(sent, id);
    final isPlanned = card != null && card.isPlanned;
    final messages = [
      if (card != null && !isPlanned && !known.hasOlder) card.message,
      // An empty main chat opens on what needs Didi.
      if (id == mainChat && known.messages.isEmpty) ..._opening(sent),
      ...known.messages,
      for (final sending in _sending)
        if (sending.conversationId == id) sending.message,
      if (isPlanned) card.message,
    ];
    return Conversation(
      messages,
      hasOlder: known.hasOlder,
      typing: known.typing,
      takesMessages: known.takesMessages,
    );
  }

  /// The card of a thread's own plan. The service does not send it as a message. It opens the thread
  /// while the plan is talked through, and closes it once there is something to decide or follow.
  static ({Message message, bool isPlanned})? _planCard(
    Workspace sent,
    String id,
  ) {
    final work = sent.works.where((work) => work.id == id).firstOrNull;
    if (work == null) return null;
    return (
      message: PersonaMessage(
        'card-$id',
        Persona.foreman,
        card: WorkCardRef(id),
      ),
      isPlanned: work.stage != WorkStage.planning,
    );
  }

  static List<Message> _opening(Workspace sent) {
    final StandingReply(:text, :cards) = whatNeedsDidi(sent);
    return [
      PersonaMessage('opening', Persona.foreman, text: text),
      for (final (index, card) in cards.indexed)
        PersonaMessage('opening-$index', Persona.foreman, card: card),
    ];
  }
}
