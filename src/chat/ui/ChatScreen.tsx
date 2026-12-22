import { useRef } from "react";
import { Button } from "../../../components/button/Button.js";
import { ChatTopBar } from "../../../components/chat-top-bar/ChatTopBar.js";
import { Composer } from "../../../components/composer/Composer.js";
import { CouncilMessage } from "../../../components/council-message/CouncilMessage.js";
import { DidiMessage } from "../../../components/didi-message/DidiMessage.js";
import { MilestoneList } from "../../../components/milestone-list/MilestoneList.js";
import { PlanCard } from "../../../components/plan-card/PlanCard.js";
import { QuestionCard } from "../../../components/question-card/QuestionCard.js";
import "../../../components/tokens.css";
import type { ChatEntry, Conversation } from "../types.js";
import "./chat.css";

export type ChatScreenProps = {
  chat: Conversation;
  /** Why the last action did not go through, in plain words. */
  error?: string;
  onBack: () => void;
  onReply: (text: string) => void;
  onOpenPlan: () => void;
  onSubmit: () => void;
};

type EntryProps = {
  entry: ChatEntry;
  /** Only the last entry can be an open question; an answered one reads as plain text. */
  open: boolean;
  onReply: (text: string) => void;
  onAnswerInOwnWords: () => void;
};

function Entry({ entry, open, onReply, onAnswerInOwnWords }: EntryProps) {
  switch (entry.kind) {
    case "council":
      return <CouncilMessage text={entry.text} lookedAt={entry.lookedAt} />;
    case "didi":
      return <DidiMessage text={entry.text} />;
    case "question":
      if (!open) return <CouncilMessage text={entry.prompt} />;
      return (
        <QuestionCard
          prompt={entry.prompt}
          choices={entry.choices}
          onChoose={(choice) => onReply(choice.label)}
          onAnswerInOwnWords={onAnswerInOwnWords}
        />
      );
  }
}

export function ChatScreen({
  chat,
  error,
  onBack,
  onReply,
  onOpenPlan,
  onSubmit,
}: ChatScreenProps) {
  const composer = useRef<HTMLTextAreaElement>(null);
  const { entries, plan, stage, councilIsWorking } = chat;
  const isEmpty = entries.length === 0;
  const lastId = entries.at(-1)?.id;

  return (
    <div className="chat-page">
      <div className="chat-page-top">
        <ChatTopBar
          title={chat.projectSlug}
          backLabel="Back"
          costUsd={chat.costUsd}
          onBack={onBack}
        />
        {!isEmpty && (
          <div className="chat-page-pinned">
            <PlanCard
              title={plan.title}
              plan={plan.plan}
              direction={plan.direction}
              needsDidi={plan.needsDidi}
              onOpen={onOpenPlan}
            />
          </div>
        )}
      </div>

      <main className="chat-page-body">
        {isEmpty ? (
          <>
            <h2 className="chat-page-title">What do you want to build?</h2>
            <p className="chat-page-muted">
              Write it the way you would say it. The Council asks about the rest.
            </p>
          </>
        ) : (
          <div className="chat-thread">
            <div className="chat-thread" role="log" aria-label="Conversation">
              {entries.map((entry) => (
                <Entry
                  key={entry.id}
                  entry={entry}
                  open={entry.id === lastId}
                  onReply={onReply}
                  onAnswerInOwnWords={() => composer.current?.focus()}
                />
              ))}
              {councilIsWorking && (
                <p className="chat-page-muted">The Council is thinking…</p>
              )}
            </div>
            {stage === "submitted" && <MilestoneList lines={chat.milestones} />}
          </div>
        )}
      </main>

      {(stage !== "submitted" || error !== undefined) && (
        <div className="chat-page-bottom">
          <div className="chat-page-actions">
            {error !== undefined && (
              <p className="chat-page-error" role="alert">
                {error}
              </p>
            )}
            {stage === "ready" && (
              <Button
                label="Submit plan"
                wide
                disabled={councilIsWorking}
                onClick={onSubmit}
              />
            )}
            {stage !== "submitted" && (
              <Composer
                inputRef={composer}
                placeholder={isEmpty ? "Your idea" : "Reply"}
                sendingPaused={councilIsWorking}
                onSend={onReply}
              />
            )}
          </div>
        </div>
      )}
    </div>
  );
}
