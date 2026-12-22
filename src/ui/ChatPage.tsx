import { useLayoutEffect, useRef } from "react";
import { ChoiceList } from "../../components/choice-list/ChoiceList.js";
import { Composer } from "../../components/composer/Composer.js";
import { CostCard } from "../../components/cost-card/CostCard.js";
import { DesignOptions } from "../../components/design-options/DesignOptions.js";
import {
  JoinedLine,
  MessageBubble,
} from "../../components/message-bubble/MessageBubble.js";
import { PageHeader } from "../../components/page-header/PageHeader.js";
import {
  PersonaAvatar,
  PersonaStack,
} from "../../components/persona-avatar/PersonaAvatar.js";
import { SuggestionPills } from "../../components/suggestion-pills/SuggestionPills.js";
import { ThreadStrip } from "../../components/thread-strip/ThreadStrip.js";
import { costBy, totalCost } from "../workspace/costs.js";
import { listNames } from "../workspace/personas.js";
import { suggestionsFor, type Suggestion } from "../workspace/suggestions.js";
import {
  MAIN_CHAT,
  type Card,
  type Choices,
  type Message,
  type Workspace,
} from "../workspace/types.js";
import { beingBuilt, needingDidi, projectName } from "../workspace/work.js";
import "./pages.css";
import { WorkCardFor, type WorkActions } from "./WorkCardFor.js";

export type ChatPageProps = {
  workspace: Workspace;
  /** `MAIN_CHAT`, or the work whose thread this is. */
  conversationId: string;
  draft: string;
  notice?: string;
  error?: string;
  actions: WorkActions;
  onDraftChange: (text: string) => void;
  onSend: (text: string) => void;
  onOpenMenu: () => void;
  onOpenMainChat: () => void;
};

const NEAR_THE_END_PX = 90;

/**
 * Keeps the newest message in view. A new message always scrolls to the end; a card that grows
 * does so only while Didi is at the end and has not just tapped something to read it.
 */
function useStayAtEnd(messageCount: number, isTyping: boolean) {
  const log = useRef<HTMLDivElement>(null);
  const atEnd = useRef(true);
  const seen = useRef(0);

  useLayoutEffect(() => {
    const element = log.current;
    if (element === null) return;
    const arrival = messageCount * 2 + (isTyping ? 1 : 0);
    if (arrival > seen.current) atEnd.current = true;
    seen.current = arrival;
    if (atEnd.current) element.scrollTop = element.scrollHeight;
  });

  return {
    ref: log,
    onScroll() {
      const element = log.current;
      if (element === null) return;
      const below = element.scrollHeight - element.scrollTop - element.clientHeight;
      atEnd.current = below < NEAR_THE_END_PX;
    },
    onClickCapture() {
      atEnd.current = false;
    },
  };
}

function mainSubtitle(workspace: Workspace): string {
  if (workspace.settings.paused) return "Everything is paused";
  const waiting = needingDidi(workspace).length;
  const building = `${beingBuilt(workspace).length} building`;
  return waiting === 0 ? building : `${building}, ${waiting} waiting for you`;
}

function ChatHeader({
  workspace,
  conversationId,
  onOpenMenu,
  onOpenMainChat,
}: Pick<
  ChatPageProps,
  "workspace" | "conversationId" | "onOpenMenu" | "onOpenMainChat"
>) {
  const work = workspace.works.find(({ id }) => id === conversationId);
  const waitingElsewhere = needingDidi(workspace).filter(({ id }) => id !== work?.id);
  const count = waitingElsewhere.length;
  if (work === undefined) {
    return (
      <PageHeader
        title="Foreman"
        subtitle={mainSubtitle(workspace)}
        start={{ icon: "menu", label: "Menu", count, onClick: onOpenMenu }}
        face={<PersonaAvatar persona="foreman" />}
      />
    );
  }
  const project = projectName(workspace, work.projectId);
  const team = work.team.length > 0 ? `, with ${listNames(work.team)}` : "";
  return (
    <PageHeader
      title={work.title}
      subtitle={`${project}${team}`}
      start={{
        icon: "back",
        label: "Back to the main chat",
        count,
        onClick: onOpenMainChat,
      }}
      aside={<PersonaStack personas={work.team} />}
    />
  );
}

function ChoicesFor({
  choices,
  onChoose,
}: {
  choices: Choices;
  onChoose: (option: string) => void;
}) {
  if (choices.answered) return null;
  return choices.sketched ? (
    <DesignOptions options={choices.options} onPick={onChoose} />
  ) : (
    <ChoiceList {...choices} onChoose={onChoose} />
  );
}

function CardFor({
  card,
  workspace,
  conversationId,
  actions,
}: Pick<ChatPageProps, "workspace" | "conversationId" | "actions"> & { card: Card }) {
  if (card.kind === "work") {
    return (
      <WorkCardFor
        workId={card.workId}
        workspace={workspace}
        actions={actions}
        inOwnThread={card.workId === conversationId}
      />
    );
  }
  const { costs, projects } = workspace;
  const byProject = costBy(
    costs,
    "projectId",
    projects.map(({ id }) => id),
  );
  return (
    <CostCard
      totalUsd={totalCost(costs)}
      byProject={byProject.map(({ key, usd }) => ({
        name: projectName(workspace, key),
        usd,
      }))}
    />
  );
}

/** Only the newest card of a plan shows in its thread, so an old one never offers "Build it". */
function isOutdatedCard(messages: Message[], index: number, threadId: string): boolean {
  const showsOwnPlan = (message: Message | undefined) =>
    message?.kind === "persona" &&
    message.card?.kind === "work" &&
    message.card.workId === threadId;
  return showsOwnPlan(messages[index]) && messages.slice(index + 1).some(showsOwnPlan);
}

function speakerOf(message: Message | undefined) {
  if (message === undefined || message.kind === "joined") return undefined;
  return message.kind === "didi" ? "didi" : message.persona;
}

function MessageLog({
  workspace,
  conversationId,
  actions,
  onSend,
}: Pick<ChatPageProps, "workspace" | "conversationId" | "actions" | "onSend">) {
  const { messages, typing } = workspace.conversations[conversationId] ?? {
    messages: [],
    typing: null,
  };
  return (
    <>
      {messages.map((message, index) => {
        if (message.kind === "joined") {
          return <JoinedLine key={message.id} {...message} />;
        }
        const speaker = speakerOf(message);
        const startsRun = speakerOf(messages[index - 1]) !== speaker;
        if (message.kind === "didi") {
          return (
            <MessageBubble
              key={message.id}
              from="didi"
              text={message.text}
              startsRun={startsRun}
            />
          );
        }
        const { choices, card } = message;
        const outdated = isOutdatedCard(messages, index, conversationId);
        return (
          <MessageBubble
            key={message.id}
            from={message.persona}
            text={message.text}
            startsRun={startsRun}
            endsRun={speakerOf(messages[index + 1]) !== speaker}
          >
            {choices && <ChoicesFor choices={choices} onChoose={onSend} />}
            {card && !outdated && (
              <CardFor
                card={card}
                workspace={workspace}
                conversationId={conversationId}
                actions={actions}
              />
            )}
            {outdated && <p className="page-quiet">Plan updated below</p>}
          </MessageBubble>
        );
      })}
      {typing && <MessageBubble from={typing} typing />}
    </>
  );
}

/** The main chat, or one idea's thread. */
export function ChatPage({
  workspace,
  conversationId,
  draft,
  notice,
  error,
  actions,
  onDraftChange,
  onSend,
  onOpenMenu,
  onOpenMainChat,
}: ChatPageProps) {
  const input = useRef<HTMLTextAreaElement>(null);
  const conversation = workspace.conversations[conversationId];
  const log = useStayAtEnd(
    conversation?.messages.length ?? 0,
    conversation?.typing != null,
  );
  const inMainChat = conversationId === MAIN_CHAT;
  const openWorks = workspace.works.filter(({ stage }) => stage !== "done");
  const threads = openWorks
    .map(({ id, title, team, need }) => ({ id, title, team, needsDidi: need !== null }))
    .sort((a, b) => Number(b.needsDidi) - Number(a.needsDidi));
  const inThread: WorkActions = {
    ...actions,
    onChangePlan: () => input.current?.focus(),
  };

  function takeSuggestion(suggestion: Suggestion) {
    switch (suggestion.kind) {
      case "say":
        return onSend(suggestion.label);
      case "open":
        return actions.onOpenThread(suggestion.workId);
      case "build":
        return actions.onBuild(suggestion.workId, suggestion.planVersion);
    }
  }

  return (
    <div className="page">
      <ChatHeader {...{ workspace, conversationId, onOpenMenu, onOpenMainChat }} />
      <div className="chat-area">
        {inMainChat && (
          <div className="chat-threads">
            <ThreadStrip threads={threads} onOpen={actions.onOpenThread} />
          </div>
        )}
        <div
          {...log}
          className={`chat-log${inMainChat && threads.length > 0 ? " chat-log--below-threads" : ""}`}
          role="log"
          aria-label={inMainChat ? "Main chat" : "Thread"}
        >
          {notice !== undefined && <p className="page-note">{notice}</p>}
          <MessageLog
            workspace={workspace}
            conversationId={conversationId}
            actions={inMainChat ? actions : inThread}
            onSend={onSend}
          />
        </div>
        <div className="chat-suggestions">
          <SuggestionPills
            pills={suggestionsFor(workspace, conversationId)}
            onTap={takeSuggestion}
          />
        </div>
      </div>
      {error !== undefined && (
        <p className="page-error" role="alert">
          {error}
        </p>
      )}
      {workspace.readOnly ? (
        <p className="chat-read-only">
          You can look at your real work here. Chatting with the team comes next.
        </p>
      ) : (
        <Composer
          inputRef={input}
          placeholder={inMainChat ? "Message Foreman" : "Message the group"}
          value={draft}
          onChange={onDraftChange}
          onSend={(text) => {
            onDraftChange("");
            onSend(text);
          }}
        />
      )}
    </div>
  );
}
